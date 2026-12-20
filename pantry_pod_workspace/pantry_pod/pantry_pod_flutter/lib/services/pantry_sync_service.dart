import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pantry_pod_client/pantry_pod_client.dart';
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart';

import '../models/pantry_controller.dart';
import 'pantry_engine.dart';

/// Local-first SQLite CRDT implementation of [PantryController] backed by
/// Serverpod 4.2's `serverpod_offline_sync` engine.
///
/// All reads and writes execute locally first against [OfflineSyncDatabaseSession]
/// with instant optimistic UI updates; [syncOnce] and [syncContinuously]
/// replicate changes to PostgreSQL whenever the backend is reachable.
class PantrySyncService extends PantryController {
  PantrySyncService({
    required this.client,
    required this.userId,
    String? databasePath,
  }) : databasePath = databasePath ?? 'pantry_pod_${userId.uuid}.db';

  final Client client;
  final UuidValue userId;
  final String databasePath;

  final _uuid = const Uuid();
  OfflineSyncDatabaseSession? _session;
  OfflineSyncSubscription? _syncSubscription;
  Timer? _retryTimer;
  int _retryAttempt = 0;
  bool _disposed = false;
  bool _initializing = false;
  bool _syncInFlight = false;
  bool _fatalSyncError = false;
  String? _lastSyncError;

  final List<StreamSubscription<dynamic>> _watchSubscriptions = [];

  List<Recipe> _recipes = [];
  List<RecipeIngredient> _ingredients = [];
  List<PantryItem> _pantryItems = [];
  List<GroceryItem> _groceryItems = [];
  SyncConnectionState _syncState = SyncConnectionState.offline;

  /// Human-readable message describing the latest sync error, if any.
  String? get lastSyncError => _lastSyncError;

  /// True once the local SQLite session has opened and seeded/loaded.
  bool get isReady => _session != null;

  UuidValue _newId() => _uuid.v4obj();

  @override
  List<Recipe> get recipes => List.unmodifiable(_recipes);

  @override
  List<PantryItem> get pantryItems => List.unmodifiable(_pantryItems);

  @override
  List<GroceryItem> get groceryItems => List.unmodifiable(_groceryItems);

  @override
  SyncConnectionState get syncState => _syncState;

  @override
  List<RecipeIngredient> ingredientsFor(UuidValue recipeId) {
    return _ingredients.where((i) => i.recipeId == recipeId).toList();
  }

  @override
  int get uncheckedGroceryCount =>
      _groceryItems.where((g) => !g.isChecked).length;

  @override
  int get pantryAlertCount => _pantryItems
      .where(
        (p) =>
            PantryConstants.isLowStock(p) || PantryConstants.isExpiringSoon(p),
      )
      .length;

  @override
  int get totalRecipeCount => _recipes.length;

  @override
  int get totalPantryCount => _pantryItems.length;

  @override
  RecipeReadiness evaluateRecipe(Recipe recipe, {int? targetServings}) {
    final recipeId = recipe.id;
    if (recipeId == null) {
      return const RecipeReadiness(
        matches: [],
        inStockCount: 0,
        totalCount: 0,
      );
    }

    return PantryEngine.computeRecipeReadiness(
      recipe: recipe,
      ingredients: ingredientsFor(recipeId),
      pantryItems: _pantryItems,
      targetServings: targetServings,
    );
  }

  /// Opens the local SQLite CRDT database, seeds first-run demo data if empty,
  /// subscribes to reactive `watch()` streams, and starts remote CRDT sync.
  Future<void> initialize() async {
    if (_initializing || _session != null || _disposed) return;
    _initializing = true;

    try {
      final session = await client.createSyncSession(
        databasePath,
        isDebugMode: kDebugMode,
        persistentUserId: userId,
      );
      if (_disposed) {
        await session.close();
        return;
      }
      _session = session;

      await _seedIfEmpty(session);
      await _reloadAllFromLocal(session);
      _attachWatchers(session);

      // Kick off sync without blocking local-first UI startup.
      unawaited(_runSyncCycle());
    } finally {
      _initializing = false;
    }
  }

  OfflineSyncDatabaseSession _requireSession() {
    final session = _session;
    if (session == null) {
      throw StateError('PantrySyncService has not been initialized yet.');
    }
    return session;
  }

  Future<void> _reloadAllFromLocal(OfflineSyncDatabaseSession session) async {
    final results = await Future.wait([
      Recipe.db.find(session),
      RecipeIngredient.db.find(session),
      PantryItem.db.find(session),
      GroceryItem.db.find(session),
    ]);
    if (_disposed) return;
    _recipes = (results[0] as List<Recipe>)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _ingredients = results[1] as List<RecipeIngredient>;
    _pantryItems = (results[2] as List<PantryItem>)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    _groceryItems = (results[3] as List<GroceryItem>)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
  }

  void _attachWatchers(OfflineSyncDatabaseSession session) {
    _watchSubscriptions.addAll([
      Recipe.db.watch(session).listen((rows) {
        if (_disposed) return;
        _recipes = List.of(rows)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        notifyListeners();
      }),
      RecipeIngredient.db.watch(session).listen((rows) {
        if (_disposed) return;
        _ingredients = rows;
        notifyListeners();
      }),
      PantryItem.db.watch(session).listen((rows) {
        if (_disposed) return;
        _pantryItems = List.of(
          rows,
        )..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        notifyListeners();
      }),
      GroceryItem.db.watch(session).listen((rows) {
        if (_disposed) return;
        _groceryItems = List.of(rows)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        notifyListeners();
      }),
    ]);
  }

  // ---------------------------------------------------------------------------
  // Sync state machine: syncOnce -> syncContinuously with clean offline fallback
  // ---------------------------------------------------------------------------

  @override
  Future<void> triggerSync() async {
    _fatalSyncError = false;
    _retryAttempt = 0;
    _retryTimer?.cancel();
    await _runSyncCycle();
  }

  Future<void> _runSyncCycle() async {
    final session = _session;
    if (session == null || _disposed || _syncInFlight || _fatalSyncError) {
      return;
    }

    _syncInFlight = true;
    _setSyncState(SyncConnectionState.syncing);

    try {
      // Cancel any stale stream before starting a fresh handshake.
      final previousSub = _syncSubscription;
      _syncSubscription = null;
      if (previousSub != null) {
        await previousSub.cancel();
      }

      // 1. One-shot handshake to push pending local changes and pull remote.
      await client.offlineSync.syncOnce(
        session,
        onMergeSuccess: _handleMergeEvent,
      );
      if (_disposed) return;

      _lastSyncError = null;
      _retryAttempt = 0;
      _setSyncState(SyncConnectionState.synced);

      // 2. Keep streaming both directions continuously.
      final sub = client.offlineSync.syncContinuously(
        session,
        onMergeSuccess: _handleMergeEvent,
      );
      _syncSubscription = sub;

      unawaited(
        sub.done.then(
          (_) {
            if (_disposed || _syncSubscription != sub) return;
            _syncSubscription = null;
            _setSyncState(SyncConnectionState.offline);
            _scheduleRetry();
          },
          onError: (Object error, StackTrace stackTrace) {
            if (_disposed || _syncSubscription != sub) return;
            _syncSubscription = null;
            _handleSyncFailure(error);
          },
        ),
      );
    } catch (error) {
      if (!_disposed) {
        _handleSyncFailure(error);
      }
    } finally {
      _syncInFlight = false;
    }
  }

  void _handleMergeEvent(OfflineSyncMergeEvent event) {
    if (_disposed) return;
    if (event is OfflineSyncReceivedMerge && event.affectedTables.isNotEmpty) {
      final session = _session;
      if (session != null) {
        unawaited(_reloadAllFromLocal(session));
      }
    }
  }

  void _handleSyncFailure(Object error) {
    _lastSyncError = error.toString();
    _setSyncState(SyncConnectionState.offline);

    if (error is OfflineSyncTablesHashMismatchException ||
        error is OfflineSyncIntegrityViolationException) {
      // Retrying won't resolve schema hash mismatch or integrity violations.
      _fatalSyncError = true;
      debugPrint('PantrySyncService fatal sync error: $error');
      return;
    }

    debugPrint('PantrySyncService offline fallback: $error');
    _scheduleRetry();
  }

  void _scheduleRetry() {
    if (_disposed || _fatalSyncError) return;
    _retryTimer?.cancel();
    final seconds = (10 * (1 << _retryAttempt.clamp(0, 3))).clamp(10, 60);
    _retryAttempt = (_retryAttempt + 1).clamp(0, 3);
    _retryTimer = Timer(Duration(seconds: seconds), () {
      if (!_disposed) {
        unawaited(_runSyncCycle());
      }
    });
  }

  void _setSyncState(SyncConnectionState next) {
    if (_syncState == next || _disposed) return;
    _syncState = next;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Recipe CRUD (optimistic local-first + column-narrowed CRDT updates)
  // ---------------------------------------------------------------------------

  @override
  Future<void> toggleFavorite(UuidValue recipeId) async {
    final session = _requireSession();
    final idx = _recipes.indexWhere((r) => r.id == recipeId);
    if (idx < 0) return;

    final current = _recipes[idx];
    final nextFavorite = !current.isFavorite;
    final now = DateTime.now();

    // Optimistic update.
    _recipes = List.of(_recipes)
      ..[idx] = current.copyWith(isFavorite: nextFavorite, updatedAt: now);
    notifyListeners();

    await Recipe.db.updateById(
      session,
      recipeId,
      columnValues: (t) => [
        t.isFavorite(nextFavorite),
        t.updatedAt(now),
      ],
    );
  }

  @override
  Future<Recipe> saveRecipe({
    UuidValue? existingId,
    required String title,
    required String category,
    required int prepMinutes,
    required int cookMinutes,
    required int baseServings,
    required String instructions,
    String? tags,
    required List<RecipeIngredientDraft> ingredients,
  }) async {
    final session = _requireSession();
    final now = DateTime.now();
    final cleanedTitle = title.trim();
    final cleanedInstructions = instructions.trim();
    final cleanedTags = (tags != null && tags.trim().isNotEmpty)
        ? tags.trim()
        : null;
    final safeServings = baseServings.clamp(1, 99);

    late final Recipe saved;
    if (existingId != null) {
      final existingIdx = _recipes.indexWhere((r) => r.id == existingId);
      final updated =
          (existingIdx >= 0
                  ? _recipes[existingIdx]
                  : Recipe(
                      id: existingId,
                      title: cleanedTitle,
                      category: category,
                      prepMinutes: prepMinutes,
                      cookMinutes: cookMinutes,
                      baseServings: safeServings,
                      instructions: cleanedInstructions,
                      tags: cleanedTags,
                      createdAt: now,
                      updatedAt: now,
                    ))
              .copyWith(
                title: cleanedTitle,
                category: category,
                prepMinutes: prepMinutes,
                cookMinutes: cookMinutes,
                baseServings: safeServings,
                instructions: cleanedInstructions,
                tags: cleanedTags,
                updatedAt: now,
              );

      // Optimistic update.
      if (existingIdx >= 0) {
        _recipes = List.of(_recipes)..[existingIdx] = updated;
      } else {
        _recipes = [updated, ..._recipes];
      }
      notifyListeners();

      saved = await Recipe.db.updateRow(
        session,
        updated,
        columns: (t) => [
          t.title,
          t.category,
          t.prepMinutes,
          t.cookMinutes,
          t.baseServings,
          t.instructions,
          t.tags,
          t.updatedAt,
        ],
      );

      // Replace child ingredient rows.
      await RecipeIngredient.db.deleteWhere(
        session,
        where: (t) => t.recipeId.equals(existingId),
      );
    } else {
      final draftRecipe = Recipe(
        id: _newId(),
        title: cleanedTitle,
        category: category,
        prepMinutes: prepMinutes,
        cookMinutes: cookMinutes,
        baseServings: safeServings,
        instructions: cleanedInstructions,
        tags: cleanedTags,
        isFavorite: false,
        createdAt: now,
        updatedAt: now,
      );

      _recipes = [draftRecipe, ..._recipes];
      notifyListeners();

      saved = await Recipe.db.insertRow(session, draftRecipe);
    }

    final recipeId = saved.id!;
    final newIngRows = <RecipeIngredient>[];
    for (final draft in ingredients) {
      final name = draft.name.trim();
      if (name.isEmpty || draft.quantity <= 0) continue;
      newIngRows.add(
        RecipeIngredient(
          id: draft.id ?? _newId(),
          recipeId: recipeId,
          name: name,
          normalizedName: PantryEngine.normalizeName(name),
          quantity: draft.quantity,
          unit: draft.unit,
          aisle: draft.aisle,
          notes: draft.notes.trim().isEmpty ? null : draft.notes.trim(),
        ),
      );
    }

    if (newIngRows.isNotEmpty) {
      await RecipeIngredient.db.insert(session, newIngRows);
    }

    _ingredients = [
      ..._ingredients.where((i) => i.recipeId != recipeId),
      ...newIngRows,
    ];
    notifyListeners();
    return saved;
  }

  @override
  Future<void> deleteRecipe(UuidValue recipeId) async {
    final session = _requireSession();

    // Optimistic update.
    _recipes = _recipes.where((r) => r.id != recipeId).toList();
    _ingredients = _ingredients.where((i) => i.recipeId != recipeId).toList();
    _groceryItems = _groceryItems
        .where((g) => g.sourceRecipeId != recipeId)
        .toList();
    notifyListeners();

    await Recipe.db.deleteWhere(
      session,
      where: (t) => t.id.equals(recipeId),
    );
  }

  // ---------------------------------------------------------------------------
  // Reconciliation actions
  // ---------------------------------------------------------------------------

  @override
  Future<int> addMissingToGrocery(Recipe recipe, int targetServings) =>
      addMissingToGroceryList(recipe, targetServings);

  /// Smart Grocery Merge: adds only deficit quantities for [recipe] scaled to
  /// [targetServings], merging into existing unchecked [GroceryItem] rows with
  /// the same `normalizedName` and compatible unit.
  Future<int> addMissingToGroceryList(Recipe recipe, int targetServings) async {
    final session = _requireSession();
    final readiness = evaluateRecipe(recipe, targetServings: targetServings);
    final now = DateTime.now();

    final actions = PantryEngine.planGroceryMerge(
      readiness: readiness,
      existingGroceryItems: _groceryItems,
      sourceRecipeId: recipe.id,
      idGenerator: _newId,
      now: now,
    );
    if (actions.isEmpty) return 0;

    // Optimistic snapshot update.
    final nextList = List.of(_groceryItems);
    for (final action in actions) {
      if (action.isUpdate) {
        final existing = action.existing!;
        final idx = nextList.indexWhere((g) => g.id == existing.id);
        if (idx >= 0) {
          nextList[idx] = existing.copyWith(
            quantity: action.newQuantity,
            sourceRecipeId: action.sourceRecipeId,
            updatedAt: now,
          );
        }
      } else if (action.newItem != null) {
        nextList.insert(0, action.newItem!);
      }
    }
    _groceryItems = nextList;
    notifyListeners();

    // Persist to local SQLite CRDT store.
    for (final action in actions) {
      if (action.isUpdate) {
        final existingId = action.existing?.id;
        if (existingId != null) {
          await GroceryItem.db.updateById(
            session,
            existingId,
            columnValues: (t) => [
              t.quantity(action.newQuantity),
              t.sourceRecipeId(action.sourceRecipeId),
              t.updatedAt(now),
            ],
          );
        }
      } else if (action.newItem != null) {
        await GroceryItem.db.insertRow(session, action.newItem!);
      }
    }

    return actions.length;
  }

  @override
  Future<int> cookAndDeduct(Recipe recipe, int targetServings) =>
      cookAndDeductFromPantry(recipe, targetServings);

  /// Deducts scaled ingredient quantities for [recipe] from pantry inventory,
  /// clamping stock strictly at `0` so quantities never go negative.
  Future<int> cookAndDeductFromPantry(Recipe recipe, int targetServings) async {
    final session = _requireSession();
    final readiness = evaluateRecipe(recipe, targetServings: targetServings);
    final now = DateTime.now();

    final updates = <(UuidValue, double)>[];
    final nextPantry = List.of(_pantryItems);

    for (final match in readiness.matches) {
      final pantry = match.pantryItem;
      final pantryId = pantry?.id;
      if (pantry == null || pantryId == null) continue;

      final remaining = PantryEngine.computeDeductedQuantity(
        pantry: pantry,
        requiredQty: match.requiredQuantity,
        ingredientUnit: match.ingredient.unit,
      );
      if (remaining == null) continue;

      final idx = nextPantry.indexWhere((p) => p.id == pantryId);
      if (idx >= 0) {
        nextPantry[idx] = nextPantry[idx].copyWith(
          quantity: remaining,
          updatedAt: now,
        );
      }
      updates.add((pantryId, remaining));
    }

    if (updates.isEmpty) return 0;

    // Optimistic update.
    _pantryItems = nextPantry;
    notifyListeners();

    for (final (id, qty) in updates) {
      await PantryItem.db.updateById(
        session,
        id,
        columnValues: (t) => [
          t.quantity(qty),
          t.updatedAt(now),
        ],
      );
    }

    return updates.length;
  }

  // ---------------------------------------------------------------------------
  // Grocery CRUD
  // ---------------------------------------------------------------------------

  @override
  Future<void> addGroceryItem({
    required String name,
    required double quantity,
    required String unit,
    required String aisle,
    UuidValue? sourceRecipeId,
  }) async {
    final session = _requireSession();
    final cleaned = name.trim();
    if (cleaned.isEmpty || quantity <= 0) return;

    final normalized = PantryEngine.normalizeName(cleaned);
    final now = DateTime.now();

    // Merge into an existing unchecked item with same normalizedName & compatible unit.
    final existingIdx = _groceryItems.indexWhere(
      (g) =>
          !g.isChecked &&
          PantryEngine.normalizeName(g.normalizedName) == normalized &&
          PantryEngine.areUnitsCompatible(unit, g.unit),
    );

    if (existingIdx >= 0) {
      final existing = _groceryItems[existingIdx];
      final existingId = existing.id;
      final addedInUnit =
          PantryEngine.convertUnit(quantity, unit, existing.unit) ?? quantity;
      final nextQty = ((existing.quantity + addedInUnit) * 100).round() / 100;

      _groceryItems = List.of(_groceryItems)
        ..[existingIdx] = existing.copyWith(quantity: nextQty, updatedAt: now);
      notifyListeners();

      if (existingId != null) {
        await GroceryItem.db.updateById(
          session,
          existingId,
          columnValues: (t) => [
            t.quantity(nextQty),
            t.updatedAt(now),
          ],
        );
      }
      return;
    }

    final item = GroceryItem(
      id: _newId(),
      name: cleaned,
      normalizedName: normalized,
      quantity: quantity,
      unit: unit,
      aisle: aisle,
      sourceRecipeId: sourceRecipeId,
      isChecked: false,
      createdAt: now,
      updatedAt: now,
    );

    _groceryItems = [item, ..._groceryItems];
    notifyListeners();

    await GroceryItem.db.insertRow(session, item);
  }

  @override
  Future<void> toggleGroceryChecked(UuidValue groceryId) async {
    final session = _requireSession();
    final idx = _groceryItems.indexWhere((g) => g.id == groceryId);
    if (idx < 0) return;

    final current = _groceryItems[idx];
    final nextChecked = !current.isChecked;
    final now = DateTime.now();

    _groceryItems = List.of(_groceryItems)
      ..[idx] = current.copyWith(isChecked: nextChecked, updatedAt: now);
    notifyListeners();

    await GroceryItem.db.updateById(
      session,
      groceryId,
      columnValues: (t) => [
        t.isChecked(nextChecked),
        t.updatedAt(now),
      ],
    );
  }

  @override
  Future<void> deleteGroceryItem(UuidValue groceryId) async {
    final session = _requireSession();

    _groceryItems = _groceryItems.where((g) => g.id != groceryId).toList();
    notifyListeners();

    await GroceryItem.db.deleteWhere(
      session,
      where: (t) => t.id.equals(groceryId),
    );
  }

  @override
  Future<int> moveCheckedToPantry() => moveCheckedGroceriesToPantry();

  /// Increments matching existing [PantryItem] rows (or creates new ones) for
  /// every checked [GroceryItem], then deletes the checked grocery rows.
  Future<int> moveCheckedGroceriesToPantry() async {
    final session = _requireSession();
    final checked = _groceryItems.where((g) => g.isChecked).toList();
    if (checked.isEmpty) return 0;

    final now = DateTime.now();
    final nextPantry = List.of(_pantryItems);
    final pantryUpdates = <(UuidValue, double)>[];
    final pantryInserts = <PantryItem>[];
    final checkedIds = <UuidValue>[];

    for (final g in checked) {
      if (g.id != null) checkedIds.add(g.id!);
      final normalized = PantryEngine.normalizeName(g.normalizedName);
      final idx = nextPantry.indexWhere(
        (p) => PantryEngine.normalizeName(p.normalizedName) == normalized,
      );

      if (idx >= 0) {
        final existing = nextPantry[idx];
        final addInUnit =
            PantryEngine.convertUnit(g.quantity, g.unit, existing.unit) ??
            g.quantity;
        final nextQty = ((existing.quantity + addInUnit) * 100).round() / 100;
        nextPantry[idx] = existing.copyWith(quantity: nextQty, updatedAt: now);
        if (existing.id != null) {
          pantryUpdates.removeWhere((u) => u.$1 == existing.id);
          pantryUpdates.add((existing.id!, nextQty));
        }
      } else {
        final created = PantryItem(
          id: _newId(),
          name: g.name,
          normalizedName: normalized,
          quantity: g.quantity,
          unit: g.unit,
          aisle: g.aisle,
          lowStockThreshold: _defaultThresholdFor(g.unit),
          updatedAt: now,
        );
        nextPantry.add(created);
        pantryInserts.add(created);
      }
    }

    // Optimistic update.
    _pantryItems = nextPantry;
    _groceryItems = _groceryItems.where((g) => !g.isChecked).toList();
    notifyListeners();

    for (final (id, qty) in pantryUpdates) {
      await PantryItem.db.updateById(
        session,
        id,
        columnValues: (t) => [
          t.quantity(qty),
          t.updatedAt(now),
        ],
      );
    }
    if (pantryInserts.isNotEmpty) {
      await PantryItem.db.insert(session, pantryInserts);
    }
    if (checkedIds.isNotEmpty) {
      await GroceryItem.db.deleteWhere(
        session,
        where: (t) => t.id.inSet(checkedIds.toSet()),
      );
    }

    return checked.length;
  }

  double _defaultThresholdFor(String unit) => switch (unit) {
    'g' || 'ml' => 100,
    'kg' || 'l' => 0.5,
    _ => 1.0,
  };

  // ---------------------------------------------------------------------------
  // Pantry CRUD
  // ---------------------------------------------------------------------------

  @override
  Future<void> upsertPantryItem({
    UuidValue? existingId,
    required String name,
    required double quantity,
    required String unit,
    required String aisle,
    required double lowStockThreshold,
    DateTime? expiresAt,
  }) async {
    final session = _requireSession();
    final cleaned = name.trim();
    if (cleaned.isEmpty) return;

    final normalized = PantryEngine.normalizeName(cleaned);
    final safeQty = quantity < 0 ? 0.0 : quantity;
    final safeThreshold = lowStockThreshold < 0 ? 0.0 : lowStockThreshold;
    final now = DateTime.now();

    final idx = existingId != null
        ? _pantryItems.indexWhere((p) => p.id == existingId)
        : _pantryItems.indexWhere(
            (p) => PantryEngine.normalizeName(p.normalizedName) == normalized,
          );

    if (idx >= 0) {
      final current = _pantryItems[idx];
      final updated = current.copyWith(
        name: cleaned,
        normalizedName: normalized,
        quantity: safeQty,
        unit: unit,
        aisle: aisle,
        lowStockThreshold: safeThreshold,
        expiresAt: expiresAt,
        updatedAt: now,
      );
      _pantryItems = List.of(_pantryItems)..[idx] = updated;
      notifyListeners();

      await PantryItem.db.updateRow(
        session,
        updated,
        columns: (t) => [
          t.name,
          t.normalizedName,
          t.quantity,
          t.unit,
          t.aisle,
          t.lowStockThreshold,
          t.expiresAt,
          t.updatedAt,
        ],
      );
    } else {
      final item = PantryItem(
        id: existingId ?? _newId(),
        name: cleaned,
        normalizedName: normalized,
        quantity: safeQty,
        unit: unit,
        aisle: aisle,
        lowStockThreshold: safeThreshold,
        expiresAt: expiresAt,
        updatedAt: now,
      );
      _pantryItems = [item, ..._pantryItems];
      notifyListeners();

      await PantryItem.db.insertRow(session, item);
    }
  }

  @override
  Future<void> adjustPantryQuantity(UuidValue itemId, double delta) async {
    final session = _requireSession();
    final idx = _pantryItems.indexWhere((p) => p.id == itemId);
    if (idx < 0) return;

    final current = _pantryItems[idx];
    final rounded = ((current.quantity + delta) * 100).round() / 100;
    final nextQty = rounded < 0 ? 0.0 : rounded;
    final now = DateTime.now();

    _pantryItems = List.of(_pantryItems)
      ..[idx] = current.copyWith(quantity: nextQty, updatedAt: now);
    notifyListeners();

    await PantryItem.db.updateById(
      session,
      itemId,
      columnValues: (t) => [
        t.quantity(nextQty),
        t.updatedAt(now),
      ],
    );
  }

  @override
  Future<void> deletePantryItem(UuidValue itemId) async {
    final session = _requireSession();

    _pantryItems = _pantryItems.where((p) => p.id != itemId).toList();
    notifyListeners();

    await PantryItem.db.deleteWhere(
      session,
      where: (t) => t.id.equals(itemId),
    );
  }

  // ---------------------------------------------------------------------------
  // CSV Export
  // ---------------------------------------------------------------------------

  @override
  String buildCsvForTab(PantryTab tab) {
    String esc(Object? value) {
      final str = value?.toString() ?? '';
      if (str.contains(',') || str.contains('"') || str.contains('\n')) {
        return '"${str.replaceAll('"', '""')}"';
      }
      return str;
    }

    final buffer = StringBuffer();
    switch (tab) {
      case PantryTab.recipes:
        buffer.writeln(
          'Title,Category,PrepMinutes,CookMinutes,BaseServings,Favorite,Tags,Readiness',
        );
        for (final r in _recipes) {
          final readiness = evaluateRecipe(r);
          buffer.writeln(
            [
              esc(r.title),
              esc(r.category),
              r.prepMinutes,
              r.cookMinutes,
              r.baseServings,
              r.isFavorite,
              esc(r.tags),
              '${readiness.inStockCount}/${readiness.totalCount}',
            ].join(','),
          );
        }
      case PantryTab.grocery:
        buffer.writeln('Name,Quantity,Unit,Aisle,Checked');
        for (final g in _groceryItems) {
          buffer.writeln(
            [
              esc(g.name),
              PantryEngine.formatQuantity(g.quantity),
              esc(g.unit),
              esc(g.aisle),
              g.isChecked,
            ].join(','),
          );
        }
      case PantryTab.pantry:
        buffer.writeln('Name,Quantity,Unit,Aisle,LowStockThreshold,ExpiresAt');
        for (final p in _pantryItems) {
          buffer.writeln(
            [
              esc(p.name),
              PantryEngine.formatQuantity(p.quantity),
              esc(p.unit),
              esc(p.aisle),
              PantryEngine.formatQuantity(p.lowStockThreshold),
              esc(p.expiresAt?.toIso8601String().split('T').first),
            ].join(','),
          );
        }
    }
    return buffer.toString();
  }

  // ---------------------------------------------------------------------------
  // First-run demo seeding (4 recipes, 10 pantry items, 4 grocery items)
  // ---------------------------------------------------------------------------

  Future<void> _seedIfEmpty(OfflineSyncDatabaseSession session) async {
    final existingRecipes = await Recipe.db.count(session);
    final existingPantry = await PantryItem.db.count(session);
    final existingGrocery = await GroceryItem.db.count(session);
    if (existingRecipes > 0 || existingPantry > 0 || existingGrocery > 0) {
      return;
    }

    final now = DateTime.now();

    PantryItem p(
      String name,
      double qty,
      String unit,
      String aisle,
      double threshold, {
      int? expiresInDays,
    }) => PantryItem(
      id: _newId(),
      name: name,
      normalizedName: PantryEngine.normalizeName(name),
      quantity: qty,
      unit: unit,
      aisle: aisle,
      lowStockThreshold: threshold,
      expiresAt: expiresInDays == null
          ? null
          : now.add(Duration(days: expiresInDays)),
      updatedAt: now,
    );

    // 10 starter PantryItem records across aisles:
    // - Well-stocked (includes unit-conversion showcase: 1 kg Oats, 1 l Milk)
    // - 2 Low Stock (Fresh Cream, Parmesan)
    // - 1 Expiring within 3 days (Paneer -> 2 days)
    final starterPantry = <PantryItem>[
      p('Paneer', 250, 'g', 'Protein', 150, expiresInDays: 2),
      p('Free-Range Eggs', 6, 'pcs', 'Dairy', 2),
      p('Rolled Oats', 1, 'kg', 'Pantry', 0.3),
      p('Whole Milk', 1, 'l', 'Dairy', 0.25),
      p('Salted Butter', 200, 'g', 'Dairy', 50),
      p('Spaghetti', 500, 'g', 'Pantry', 150),
      p('Garlic', 6, 'pcs', 'Produce', 2),
      p('Onions', 4, 'pcs', 'Produce', 1),
      p('Fresh Cream', 80, 'ml', 'Dairy', 100), // Low stock
      p('Parmesan', 30, 'g', 'Dairy', 50), // Low stock
    ];

    final starterRecipes = <Recipe>[];
    final starterIngredients = <RecipeIngredient>[];

    void addRecipe({
      required String title,
      required String category,
      required int prep,
      required int cook,
      required int servings,
      required String tags,
      required bool favorite,
      required String instructions,
      required List<(String, double, String, String, String?)> items,
    }) {
      final id = _newId();
      starterRecipes.add(
        Recipe(
          id: id,
          title: title,
          category: category,
          prepMinutes: prep,
          cookMinutes: cook,
          baseServings: servings,
          instructions: instructions,
          tags: tags,
          isFavorite: favorite,
          createdAt: now,
          updatedAt: now,
        ),
      );
      for (final item in items) {
        starterIngredients.add(
          RecipeIngredient(
            id: _newId(),
            recipeId: id,
            name: item.$1,
            normalizedName: PantryEngine.normalizeName(item.$1),
            quantity: item.$2,
            unit: item.$3,
            aisle: item.$4,
            notes: item.$5,
          ),
        );
      }
    }

    // 4 realistic recipes.
    addRecipe(
      title: 'Paneer Tikka Masala',
      category: 'Dinner',
      prep: 15,
      cook: 25,
      servings: 2,
      tags: 'vegetarian,high-protein,comfort',
      favorite: true,
      instructions:
          '1. Cube paneer and pan-sear in butter until golden on the edges.\n'
          '2. Saute finely diced onions and minced garlic until caramelized.\n'
          '3. Stir in garam masala and tomato puree; simmer 10 minutes until rich.\n'
          '4. Fold in fresh cream and seared paneer; warm gently for 4 minutes.\n'
          '5. Finish with kasuri methi and serve hot with naan or rice.',
      items: [
        ('Paneer', 250, 'g', 'Protein', 'cubed'),
        ('Onions', 2, 'pcs', 'Produce', 'finely diced'),
        ('Garlic', 3, 'pcs', 'Produce', 'minced'),
        ('Salted Butter', 30, 'g', 'Dairy', null),
        ('Fresh Cream', 120, 'ml', 'Dairy', 'deficit vs 80 ml stocked'),
        ('Tomato Puree', 200, 'ml', 'Pantry', null),
        ('Garam Masala', 2, 'tsp', 'Spices', null),
      ],
    );

    addRecipe(
      title: 'High-Protein Oats Bowl',
      category: 'Breakfast',
      prep: 5,
      cook: 6,
      servings: 1,
      tags: 'high-protein,quick,vegetarian',
      favorite: true,
      instructions:
          '1. Combine rolled oats and whole milk in a small saucepan over medium heat.\n'
          '2. Simmer gently for 5 minutes, stirring until thick and creamy.\n'
          '3. Fold in a knob of butter for silkiness and serve immediately.\n'
          '4. Top with your favorite seeds or seasonal fruit if desired.',
      items: [
        ('Rolled Oats', 80, 'g', 'Pantry', 'tests g vs kg conversion'),
        ('Whole Milk', 250, 'ml', 'Dairy', 'tests ml vs l conversion'),
        ('Salted Butter', 5, 'g', 'Dairy', 'optional finish'),
      ],
    );

    addRecipe(
      title: 'Garlic Butter Pasta',
      category: 'Dinner',
      prep: 8,
      cook: 15,
      servings: 2,
      tags: 'quick,vegetarian,weeknight',
      favorite: false,
      instructions:
          '1. Boil spaghetti in generously salted water until al dente; reserve 1/2 cup pasta water.\n'
          '2. Slowly melt butter in a wide skillet and toast sliced garlic until fragrant.\n'
          '3. Toss drained spaghetti into the garlic butter with splashes of pasta water.\n'
          '4. Shower with grated parmesan and parsley; toss until glossy.',
      items: [
        ('Spaghetti', 220, 'g', 'Pantry', null),
        ('Salted Butter', 45, 'g', 'Dairy', null),
        ('Garlic', 4, 'pcs', 'Produce', 'thinly sliced'),
        ('Parmesan', 60, 'g', 'Dairy', 'low stock: 30 g on hand'),
        ('Fresh Parsley', 15, 'g', 'Produce', 'finely chopped'),
      ],
    );

    addRecipe(
      title: 'Masala Omelette',
      category: 'Breakfast',
      prep: 5,
      cook: 5,
      servings: 1,
      tags: 'high-protein,quick,gluten-free',
      favorite: false,
      instructions:
          '1. Whisk eggs with a splash of milk until airy.\n'
          '2. Saute finely chopped onion and garlic in butter for 2 minutes.\n'
          '3. Pour eggs over aromatics and tilt pan to set evenly.\n'
          '4. Fold once the top is softly set and serve hot.',
      items: [
        ('Free-Range Eggs', 3, 'pcs', 'Dairy', null),
        ('Onions', 0.5, 'pcs', 'Produce', 'finely chopped'),
        ('Garlic', 1, 'pcs', 'Produce', 'minced'),
        ('Whole Milk', 2, 'tbsp', 'Dairy', 'tests tbsp vs l conversion'),
        ('Salted Butter', 10, 'g', 'Dairy', null),
      ],
    );

    // 4 starter GroceryItem records grouped across aisles.
    final starterGroceries = <GroceryItem>[
      GroceryItem(
        id: _newId(),
        name: 'Fresh Parsley',
        normalizedName: 'fresh parsley',
        quantity: 20,
        unit: 'g',
        aisle: 'Produce',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
      GroceryItem(
        id: _newId(),
        name: 'Tomato Puree',
        normalizedName: 'tomato puree',
        quantity: 250,
        unit: 'ml',
        aisle: 'Pantry',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
      GroceryItem(
        id: _newId(),
        name: 'Garam Masala',
        normalizedName: 'garam masala',
        quantity: 50,
        unit: 'g',
        aisle: 'Spices',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
      GroceryItem(
        id: _newId(),
        name: 'Greek Yogurt',
        normalizedName: 'greek yogurt',
        quantity: 400,
        unit: 'g',
        aisle: 'Dairy',
        isChecked: true,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    await PantryItem.db.insert(session, starterPantry);
    await Recipe.db.insert(session, starterRecipes);
    await RecipeIngredient.db.insert(session, starterIngredients);
    await GroceryItem.db.insert(session, starterGroceries);
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _retryTimer?.cancel();
    for (final sub in _watchSubscriptions) {
      unawaited(sub.cancel());
    }
    _watchSubscriptions.clear();
    // Always cancel sync before closing the local SQLite database session.
    final syncSub = _syncSubscription;
    final session = _session;
    _syncSubscription = null;
    _session = null;
    if (syncSub != null && session != null) {
      unawaited(syncSub.cancel().whenComplete(session.close));
    } else if (syncSub != null) {
      unawaited(syncSub.cancel());
    } else if (session != null) {
      unawaited(session.close());
    }
    super.dispose();
  }
}
