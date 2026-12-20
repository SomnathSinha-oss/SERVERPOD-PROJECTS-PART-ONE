import 'package:flutter/foundation.dart';
import 'package:pantry_pod_client/pantry_pod_client.dart';

import '../services/pantry_engine.dart';
export '../services/pantry_engine.dart'
    show IngredientMatch, PantryMatchStatus, RecipeReadiness;

/// Top-level workspace sections in PantryPod.
enum PantryTab {
  recipes,
  grocery,
  pantry,
}

/// Quick filter pills applied to the Recipe Vault.
enum RecipeQuickFilter {
  all,
  favorites,
  canCookNow,
}

/// Stock status filter applied to Pantry Inventory.
enum PantryStockFilter {
  all,
  lowStock,
  expiringSoon,
}

/// Live replication state displayed in the sidebar Sync Status Pill.
enum SyncConnectionState {
  offline,
  syncing,
  synced,
}

/// Canonical constants shared across Recipe Vault, Grocery List, and Pantry.
abstract final class PantryConstants {
  static const List<String> categories = [
    'Breakfast',
    'Lunch',
    'Dinner',
    'Snack',
    'Dessert',
  ];

  static const List<String> units = [
    'g',
    'kg',
    'ml',
    'l',
    'tsp',
    'tbsp',
    'cup',
    'pcs',
  ];

  static const List<String> aisles = [
    'Produce',
    'Protein',
    'Dairy',
    'Pantry',
    'Spices',
    'Bakery',
    'Other',
  ];

  /// Normalizes an ingredient/item name for case-insensitive matching.
  static String normalizeName(String raw) => PantryEngine.normalizeName(raw);

  /// Parses comma-separated recipe tags into a clean list.
  static List<String> parseTags(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const [];
    return raw
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();
  }

  /// Formats a numeric quantity cleanly (e.g., `2`, `1.5`, `250`, `0.25`).
  static String formatQty(double value) => PantryEngine.formatQuantity(value);

  /// Formats a quantity paired with its unit (e.g., `1.5 cup`, `250 g`).
  static String formatQtyWithUnit(double value, String unit) =>
      PantryEngine.formatQuantityWithUnit(value, unit);

  /// Converts a quantity between compatible units, or returns null if incompatible.
  static double? convertUnit(double qty, String fromUnit, String toUnit) =>
      PantryEngine.convertUnit(qty, fromUnit, toUnit);

  /// Formats a relative expiration label for a pantry item.
  static String formatExpiryLabel(DateTime expiresAt, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final target = DateTime(expiresAt.year, expiresAt.month, expiresAt.day);
    final days = target.difference(startOfToday).inDays;
    if (days < 0) return 'EXPIRED ${days.abs()}D';
    if (days == 0) return 'EXP TODAY';
    if (days == 1) return 'EXP 1D';
    if (days <= 7) return 'EXP ${days}D';
    final month = expiresAt.month.toString().padLeft(2, '0');
    final day = expiresAt.day.toString().padLeft(2, '0');
    return 'EXP $month/$day';
  }

  /// Returns true when the pantry item is expired.
  static bool isExpired(PantryItem item, {DateTime? now}) {
    final exp = item.expiresAt;
    if (exp == null) return false;
    final today = now ?? DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final target = DateTime(exp.year, exp.month, exp.day);
    return target.isBefore(startOfToday);
  }

  /// Returns true when the pantry item expires within [withinDays] days (or already expired).
  static bool isExpiringSoon(
    PantryItem item, {
    int withinDays = 4,
    DateTime? now,
  }) {
    final exp = item.expiresAt;
    if (exp == null) return false;
    final today = now ?? DateTime.now();
    final startOfToday = DateTime(today.year, today.month, today.day);
    final target = DateTime(exp.year, exp.month, exp.day);
    final days = target.difference(startOfToday).inDays;
    return days <= withinDays;
  }

  /// Returns true when the pantry item is at or below its low-stock threshold.
  static bool isLowStock(PantryItem item) =>
      item.quantity <= item.lowStockThreshold;
}

/// Mutable draft row used by the Create/Edit Recipe modal.
class RecipeIngredientDraft {
  RecipeIngredientDraft({
    this.id,
    this.name = '',
    this.quantity = 1,
    this.unit = 'pcs',
    this.aisle = 'Pantry',
    this.notes = '',
  });

  final UuidValue? id;
  String name;
  double quantity;
  String unit;
  String aisle;
  String notes;

  factory RecipeIngredientDraft.fromModel(RecipeIngredient model) {
    return RecipeIngredientDraft(
      id: model.id,
      name: model.name,
      quantity: model.quantity,
      unit: model.unit,
      aisle: model.aisle,
      notes: model.notes ?? '',
    );
  }
}

/// Abstract controller interface decoupling PantryPod's Flutter UI from the
/// underlying persistence & Serverpod offline-sync implementation.
abstract class PantryController extends ChangeNotifier {
  // Data snapshots.
  List<Recipe> get recipes;
  List<PantryItem> get pantryItems;
  List<GroceryItem> get groceryItems;
  SyncConnectionState get syncState;

  /// Returns all ingredient rows belonging to [recipeId].
  List<RecipeIngredient> ingredientsFor(UuidValue recipeId);

  // Derived counters.
  int get uncheckedGroceryCount;
  int get pantryAlertCount;
  int get totalRecipeCount;
  int get totalPantryCount;

  /// Evaluates pantry readiness for [recipe] scaled to [targetServings]
  /// (defaults to `recipe.baseServings`).
  RecipeReadiness evaluateRecipe(Recipe recipe, {int? targetServings});

  // Sync action.
  Future<void> triggerSync();

  // Recipe mutations.
  Future<void> toggleFavorite(UuidValue recipeId);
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
  });
  Future<void> deleteRecipe(UuidValue recipeId);

  /// Adds only missing/deficit scaled ingredient quantities for [recipe] to the
  /// grocery list. Returns the number of grocery items created or updated.
  Future<int> addMissingToGrocery(Recipe recipe, int targetServings);

  /// Deducts scaled ingredient quantities for [recipe] from pantry inventory.
  /// Returns the number of pantry items updated.
  Future<int> cookAndDeduct(Recipe recipe, int targetServings);

  // Grocery mutations.
  Future<void> addGroceryItem({
    required String name,
    required double quantity,
    required String unit,
    required String aisle,
    UuidValue? sourceRecipeId,
  });
  Future<void> toggleGroceryChecked(UuidValue groceryId);
  Future<void> deleteGroceryItem(UuidValue groceryId);

  /// Moves all checked grocery items into pantry inventory and removes them
  /// from the grocery list. Returns the count moved.
  Future<int> moveCheckedToPantry();

  // Pantry mutations.
  Future<void> upsertPantryItem({
    UuidValue? existingId,
    required String name,
    required double quantity,
    required String unit,
    required String aisle,
    required double lowStockThreshold,
    DateTime? expiresAt,
  });
  Future<void> adjustPantryQuantity(UuidValue itemId, double delta);
  Future<void> deletePantryItem(UuidValue itemId);

  /// Serializes the active tab's data as RFC-4180 CSV.
  String buildCsvForTab(PantryTab tab);

  /// Serializes both Smart Grocery List and Pantry Inventory as UTF-8 BOM CSV.
  String buildCombinedCsv() => PantryEngine.buildCombinedInventoryCsv(
    groceryItems: groceryItems,
    pantryItems: pantryItems,
  );
}

/// Deterministic, realistic in-memory [PantryController] used for immediate
/// local UI/UX interaction before wiring Serverpod's SQLite sync session.
class InMemoryPantryController extends PantryController {
  InMemoryPantryController({bool seedDemoData = true}) {
    if (seedDemoData) {
      _seed();
    }
  }

  final List<Recipe> _recipes = [];
  final List<RecipeIngredient> _ingredients = [];
  final List<PantryItem> _pantryItems = [];
  final List<GroceryItem> _groceryItems = [];
  SyncConnectionState _syncState = SyncConnectionState.synced;

  final _uuid = const Uuid();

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

  @override
  Future<void> triggerSync() async {
    if (_syncState == SyncConnectionState.syncing) return;
    _syncState = SyncConnectionState.syncing;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 650));
    _syncState = SyncConnectionState.synced;
    notifyListeners();
  }

  @override
  Future<void> toggleFavorite(UuidValue recipeId) async {
    final idx = _recipes.indexWhere((r) => r.id == recipeId);
    if (idx < 0) return;
    final current = _recipes[idx];
    _recipes[idx] = current.copyWith(
      isFavorite: !current.isFavorite,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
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
    final now = DateTime.now();
    final cleanedTitle = title.trim();
    final cleanedTags = (tags != null && tags.trim().isNotEmpty)
        ? tags.trim()
        : null;

    Recipe saved;
    if (existingId != null) {
      final idx = _recipes.indexWhere((r) => r.id == existingId);
      if (idx >= 0) {
        saved = _recipes[idx].copyWith(
          title: cleanedTitle,
          category: category,
          prepMinutes: prepMinutes,
          cookMinutes: cookMinutes,
          baseServings: baseServings,
          instructions: instructions.trim(),
          tags: cleanedTags,
          updatedAt: now,
        );
        _recipes[idx] = saved;
      } else {
        saved = Recipe(
          id: existingId,
          title: cleanedTitle,
          category: category,
          prepMinutes: prepMinutes,
          cookMinutes: cookMinutes,
          baseServings: baseServings,
          instructions: instructions.trim(),
          tags: cleanedTags,
          createdAt: now,
          updatedAt: now,
        );
        _recipes.insert(0, saved);
      }
      _ingredients.removeWhere((i) => i.recipeId == existingId);
    } else {
      final id = _newId();
      saved = Recipe(
        id: id,
        title: cleanedTitle,
        category: category,
        prepMinutes: prepMinutes,
        cookMinutes: cookMinutes,
        baseServings: baseServings,
        instructions: instructions.trim(),
        tags: cleanedTags,
        createdAt: now,
        updatedAt: now,
      );
      _recipes.insert(0, saved);
    }

    final recipeId = saved.id!;
    for (final draft in ingredients) {
      if (draft.name.trim().isEmpty || draft.quantity <= 0) continue;
      _ingredients.add(
        RecipeIngredient(
          id: draft.id ?? _newId(),
          recipeId: recipeId,
          name: draft.name.trim(),
          normalizedName: PantryConstants.normalizeName(draft.name),
          quantity: draft.quantity,
          unit: draft.unit,
          aisle: draft.aisle,
          notes: draft.notes.trim().isEmpty ? null : draft.notes.trim(),
        ),
      );
    }

    notifyListeners();
    return saved;
  }

  @override
  Future<void> deleteRecipe(UuidValue recipeId) async {
    _recipes.removeWhere((r) => r.id == recipeId);
    _ingredients.removeWhere((i) => i.recipeId == recipeId);
    _groceryItems.removeWhere((g) => g.sourceRecipeId == recipeId);
    notifyListeners();
  }

  @override
  Future<int> addMissingToGrocery(Recipe recipe, int targetServings) async {
    final readiness = evaluateRecipe(recipe, targetServings: targetServings);
    final actions = PantryEngine.planGroceryMerge(
      readiness: readiness,
      existingGroceryItems: _groceryItems,
      sourceRecipeId: recipe.id,
      idGenerator: _newId,
    );
    if (actions.isEmpty) return 0;

    final now = DateTime.now();
    for (final action in actions) {
      if (action.isUpdate) {
        final existing = action.existing!;
        final idx = _groceryItems.indexWhere((g) => g.id == existing.id);
        if (idx >= 0) {
          _groceryItems[idx] = existing.copyWith(
            quantity: action.newQuantity,
            sourceRecipeId: action.sourceRecipeId,
            updatedAt: now,
          );
        }
      } else if (action.newItem != null) {
        _groceryItems.insert(0, action.newItem!);
      }
    }

    notifyListeners();
    return actions.length;
  }

  @override
  Future<int> cookAndDeduct(Recipe recipe, int targetServings) async {
    final readiness = evaluateRecipe(recipe, targetServings: targetServings);
    final now = DateTime.now();
    var updated = 0;

    for (final match in readiness.matches) {
      final pantry = match.pantryItem;
      if (pantry == null) continue;
      final idx = _pantryItems.indexWhere((p) => p.id == pantry.id);
      if (idx < 0) continue;

      final remaining = PantryEngine.computeDeductedQuantity(
        pantry: pantry,
        requiredQty: match.requiredQuantity,
        ingredientUnit: match.ingredient.unit,
      );
      if (remaining == null) continue;

      _pantryItems[idx] = pantry.copyWith(
        quantity: remaining,
        updatedAt: now,
      );
      updated++;
    }

    if (updated > 0) notifyListeners();
    return updated;
  }

  @override
  Future<void> addGroceryItem({
    required String name,
    required double quantity,
    required String unit,
    required String aisle,
    UuidValue? sourceRecipeId,
  }) async {
    final cleaned = name.trim();
    if (cleaned.isEmpty || quantity <= 0) return;
    final normalized = PantryConstants.normalizeName(cleaned);
    final now = DateTime.now();

    final existingIdx = _groceryItems.indexWhere(
      (g) => !g.isChecked && g.normalizedName == normalized,
    );
    if (existingIdx >= 0) {
      final existing = _groceryItems[existingIdx];
      final addedInUnit =
          PantryConstants.convertUnit(quantity, unit, existing.unit) ??
          quantity;
      _groceryItems[existingIdx] = existing.copyWith(
        quantity: existing.quantity + addedInUnit,
        updatedAt: now,
      );
    } else {
      _groceryItems.insert(
        0,
        GroceryItem(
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
        ),
      );
    }
    notifyListeners();
  }

  @override
  Future<void> toggleGroceryChecked(UuidValue groceryId) async {
    final idx = _groceryItems.indexWhere((g) => g.id == groceryId);
    if (idx < 0) return;
    final item = _groceryItems[idx];
    _groceryItems[idx] = item.copyWith(
      isChecked: !item.isChecked,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  @override
  Future<void> deleteGroceryItem(UuidValue groceryId) async {
    _groceryItems.removeWhere((g) => g.id == groceryId);
    notifyListeners();
  }

  @override
  Future<int> moveCheckedToPantry() async {
    final checked = _groceryItems.where((g) => g.isChecked).toList();
    if (checked.isEmpty) return 0;

    final now = DateTime.now();
    for (final item in checked) {
      final idx = _pantryItems.indexWhere(
        (p) => p.normalizedName == item.normalizedName,
      );
      if (idx >= 0) {
        final existing = _pantryItems[idx];
        final addInUnit =
            PantryConstants.convertUnit(
              item.quantity,
              item.unit,
              existing.unit,
            ) ??
            item.quantity;
        _pantryItems[idx] = existing.copyWith(
          quantity: ((existing.quantity + addInUnit) * 100).round() / 100,
          updatedAt: now,
        );
      } else {
        _pantryItems.add(
          PantryItem(
            id: _newId(),
            name: item.name,
            normalizedName: item.normalizedName,
            quantity: item.quantity,
            unit: item.unit,
            aisle: item.aisle,
            lowStockThreshold: _defaultThresholdFor(item.unit),
            updatedAt: now,
          ),
        );
      }
    }

    _groceryItems.removeWhere((g) => g.isChecked);
    notifyListeners();
    return checked.length;
  }

  double _defaultThresholdFor(String unit) => switch (unit) {
    'g' || 'ml' => 100,
    'kg' || 'l' => 0.5,
    _ => 1.0,
  };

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
    final cleaned = name.trim();
    if (cleaned.isEmpty) return;
    final normalized = PantryConstants.normalizeName(cleaned);
    final now = DateTime.now();

    final idx = existingId != null
        ? _pantryItems.indexWhere((p) => p.id == existingId)
        : _pantryItems.indexWhere((p) => p.normalizedName == normalized);

    if (idx >= 0) {
      final current = _pantryItems[idx];
      _pantryItems[idx] = current.copyWith(
        name: cleaned,
        normalizedName: normalized,
        quantity: quantity.clamp(0, double.infinity),
        unit: unit,
        aisle: aisle,
        lowStockThreshold: lowStockThreshold.clamp(0, double.infinity),
        expiresAt: expiresAt,
        updatedAt: now,
      );
    } else {
      _pantryItems.insert(
        0,
        PantryItem(
          id: existingId ?? _newId(),
          name: cleaned,
          normalizedName: normalized,
          quantity: quantity.clamp(0, double.infinity),
          unit: unit,
          aisle: aisle,
          lowStockThreshold: lowStockThreshold.clamp(0, double.infinity),
          expiresAt: expiresAt,
          updatedAt: now,
        ),
      );
    }
    notifyListeners();
  }

  @override
  Future<void> adjustPantryQuantity(UuidValue itemId, double delta) async {
    final idx = _pantryItems.indexWhere((p) => p.id == itemId);
    if (idx < 0) return;
    final current = _pantryItems[idx];
    final next = ((current.quantity + delta) * 100).round() / 100;
    _pantryItems[idx] = current.copyWith(
      quantity: next < 0 ? 0 : next,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  @override
  Future<void> deletePantryItem(UuidValue itemId) async {
    _pantryItems.removeWhere((p) => p.id == itemId);
    notifyListeners();
  }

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
              PantryConstants.formatQty(g.quantity),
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
              PantryConstants.formatQty(p.quantity),
              esc(p.unit),
              esc(p.aisle),
              PantryConstants.formatQty(p.lowStockThreshold),
              esc(p.expiresAt?.toIso8601String().split('T').first),
            ].join(','),
          );
        }
    }
    return buffer.toString();
  }

  void _seed() {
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
      normalizedName: PantryConstants.normalizeName(name),
      quantity: qty,
      unit: unit,
      aisle: aisle,
      lowStockThreshold: threshold,
      expiresAt: expiresInDays == null
          ? null
          : now.add(Duration(days: expiresInDays)),
      updatedAt: now,
    );

    _pantryItems.addAll([
      p('Salmon Fillet', 400, 'g', 'Protein', 250, expiresInDays: 2),
      p('Chicken Breast', 500, 'g', 'Protein', 300, expiresInDays: 3),
      p('Free-Range Eggs', 8, 'pcs', 'Dairy', 4, expiresInDays: 9),
      p('Greek Yogurt', 350, 'g', 'Dairy', 150, expiresInDays: 2),
      p('Parmesan', 90, 'g', 'Dairy', 50, expiresInDays: 14),
      p('Salted Butter', 120, 'g', 'Dairy', 50),
      p('Baby Spinach', 140, 'g', 'Produce', 100, expiresInDays: 1),
      p('Cherry Tomatoes', 250, 'g', 'Produce', 120, expiresInDays: 4),
      p('Garlic', 6, 'pcs', 'Produce', 2),
      p('Lemon', 2, 'pcs', 'Produce', 1, expiresInDays: 5),
      p('Avocado', 1, 'pcs', 'Produce', 2, expiresInDays: -1),
      p('Sourdough Bread', 4, 'pcs', 'Bakery', 2, expiresInDays: 2),
      p('Olive Oil', 480, 'ml', 'Pantry', 100),
      p('Jasmine Rice', 900, 'g', 'Pantry', 300),
      p('Spaghetti', 400, 'g', 'Pantry', 200),
      p('Rolled Oats', 600, 'g', 'Pantry', 200),
      p('Soy Sauce', 120, 'ml', 'Pantry', 60),
      p('Honey', 180, 'ml', 'Pantry', 50),
      p('Smoked Paprika', 25, 'g', 'Spices', 10),
      p('Black Pepper', 30, 'g', 'Spices', 8),
      p('Sea Salt', 150, 'g', 'Spices', 30),
    ]);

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
      _recipes.add(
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
        _ingredients.add(
          RecipeIngredient(
            id: _newId(),
            recipeId: id,
            name: item.$1,
            normalizedName: PantryConstants.normalizeName(item.$1),
            quantity: item.$2,
            unit: item.$3,
            aisle: item.$4,
            notes: item.$5,
          ),
        );
      }
    }

    addRecipe(
      title: 'Miso Lemon Seared Salmon',
      category: 'Dinner',
      prep: 10,
      cook: 14,
      servings: 2,
      tags: 'high-protein,quick,omega-3',
      favorite: true,
      instructions:
          '1. Pat salmon fillets dry and score the skin lightly.\n'
          '2. Whisk soy sauce, honey, lemon juice, and grated garlic into a glaze.\n'
          '3. Sear salmon skin-side down in olive oil over medium-high heat for 5 minutes until crisp.\n'
          '4. Flip, brush with glaze, and cook 3 minutes until glossy.\n'
          '5. Serve over steamed jasmine rice with wilted baby spinach.',
      items: [
        ('Salmon Fillet', 320, 'g', 'Protein', 'skin-on preferred'),
        ('Jasmine Rice', 180, 'g', 'Pantry', 'rinsed'),
        ('Baby Spinach', 80, 'g', 'Produce', null),
        ('Soy Sauce', 2, 'tbsp', 'Pantry', null),
        ('Honey', 1, 'tbsp', 'Pantry', null),
        ('Lemon', 1, 'pcs', 'Produce', 'zest + juice'),
        ('Garlic', 2, 'pcs', 'Produce', 'finely grated'),
        ('Olive Oil', 1, 'tbsp', 'Pantry', null),
      ],
    );

    addRecipe(
      title: 'Garlic Butter Pomodoro Pasta',
      category: 'Dinner',
      prep: 8,
      cook: 18,
      servings: 2,
      tags: 'vegetarian,weeknight,comfort',
      favorite: false,
      instructions:
          '1. Boil salted water and cook spaghetti until just al dente, reserving 1/2 cup pasta water.\n'
          '2. Halve cherry tomatoes and gently sizzle sliced garlic in olive oil.\n'
          '3. Blister tomatoes with sea salt and black pepper for 6 minutes until jammy.\n'
          '4. Fold in butter, pasta, and splashes of starchy water until emulsified.\n'
          '5. Finish with grated parmesan and cracked pepper.',
      items: [
        ('Spaghetti', 220, 'g', 'Pantry', null),
        ('Cherry Tomatoes', 220, 'g', 'Produce', 'halved'),
        ('Garlic', 3, 'pcs', 'Produce', 'thinly sliced'),
        ('Salted Butter', 30, 'g', 'Dairy', 'cold, cubed'),
        ('Parmesan', 45, 'g', 'Dairy', 'freshly grated'),
        ('Fresh Basil', 15, 'g', 'Produce', 'torn to serve'),
        ('Olive Oil', 2, 'tbsp', 'Pantry', null),
      ],
    );

    addRecipe(
      title: 'Sourdough Avocado Egg Toast',
      category: 'Breakfast',
      prep: 5,
      cook: 6,
      servings: 2,
      tags: 'high-protein,quick,vegetarian',
      favorite: true,
      instructions:
          '1. Toast sourdough slices until deeply golden and crisp.\n'
          '2. Mash avocado with lemon juice, sea salt, and smoked paprika.\n'
          '3. Fry or poach eggs until whites are set and yolks remain jammy.\n'
          '4. Spread avocado generously over toast, top with eggs, and dust with paprika.',
      items: [
        ('Sourdough Bread', 2, 'pcs', 'Bakery', 'thick-cut'),
        ('Avocado', 1, 'pcs', 'Produce', 'ripe'),
        ('Free-Range Eggs', 2, 'pcs', 'Dairy', null),
        ('Lemon', 0.5, 'pcs', 'Produce', null),
        ('Smoked Paprika', 0.5, 'tsp', 'Spices', null),
        ('Sea Salt', 0.5, 'tsp', 'Spices', null),
      ],
    );

    addRecipe(
      title: 'Smoked Paprika Chicken Bowl',
      category: 'Lunch',
      prep: 12,
      cook: 16,
      servings: 2,
      tags: 'high-protein,meal-prep,gluten-free',
      favorite: false,
      instructions:
          '1. Cube chicken breast and toss with olive oil, smoked paprika, salt, and pepper.\n'
          '2. Pan-roast chicken on high heat for 7–8 minutes until caramelized.\n'
          '3. Whisk Greek yogurt with lemon zest and a pinch of garlic.\n'
          '4. Build bowls with jasmine rice, spinach, cherry tomatoes, and chicken.\n'
          '5. Dollop yogurt sauce over the top.',
      items: [
        ('Chicken Breast', 350, 'g', 'Protein', 'cubed'),
        ('Jasmine Rice', 200, 'g', 'Pantry', null),
        ('Baby Spinach', 60, 'g', 'Produce', null),
        ('Cherry Tomatoes', 120, 'g', 'Produce', null),
        ('Greek Yogurt', 120, 'g', 'Dairy', 'for sauce'),
        ('Smoked Paprika', 1.5, 'tsp', 'Spices', null),
        ('Cucumber', 1, 'pcs', 'Produce', 'diced'),
      ],
    );

    addRecipe(
      title: 'Whipped Honey Oat Parfait',
      category: 'Snack',
      prep: 5,
      cook: 4,
      servings: 2,
      tags: 'quick,no-bake,vegetarian',
      favorite: false,
      instructions:
          '1. Toast rolled oats in a dry skillet for 3–4 minutes until nutty and golden.\n'
          '2. Whisk Greek yogurt with honey until silky.\n'
          '3. Layer yogurt, toasted oats, and fresh berries in chilled glasses.\n'
          '4. Drizzle lightly with remaining honey and serve immediately.',
      items: [
        ('Greek Yogurt', 240, 'g', 'Dairy', null),
        ('Rolled Oats', 80, 'g', 'Pantry', null),
        ('Honey', 2, 'tbsp', 'Pantry', null),
        ('Blueberries', 120, 'g', 'Produce', 'fresh'),
      ],
    );

    addRecipe(
      title: 'Dark Chocolate Espresso Mousse',
      category: 'Dessert',
      prep: 15,
      cook: 5,
      servings: 4,
      tags: 'make-ahead,vegetarian',
      favorite: true,
      instructions:
          '1. Melt dark chocolate gently with butter over a simmering water bath.\n'
          '2. Whisk in brewed espresso and a pinch of sea salt; cool slightly.\n'
          '3. Whip egg whites to soft peaks and fold carefully into chocolate.\n'
          '4. Spoon into ramekins and chill at least 2 hours before serving.',
      items: [
        ('Dark Chocolate 70%', 180, 'g', 'Pantry', 'chopped'),
        ('Salted Butter', 40, 'g', 'Dairy', null),
        ('Free-Range Eggs', 3, 'pcs', 'Dairy', 'separated'),
        ('Espresso', 60, 'ml', 'Pantry', 'freshly brewed'),
        ('Sea Salt', 0.25, 'tsp', 'Spices', 'flaky'),
      ],
    );

    _groceryItems.addAll([
      GroceryItem(
        id: _newId(),
        name: 'Fresh Basil',
        normalizedName: 'fresh basil',
        quantity: 20,
        unit: 'g',
        aisle: 'Produce',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
      GroceryItem(
        id: _newId(),
        name: 'Blueberries',
        normalizedName: 'blueberries',
        quantity: 150,
        unit: 'g',
        aisle: 'Produce',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
      GroceryItem(
        id: _newId(),
        name: 'Dark Chocolate 70%',
        normalizedName: 'dark chocolate 70%',
        quantity: 200,
        unit: 'g',
        aisle: 'Pantry',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
      GroceryItem(
        id: _newId(),
        name: 'Cucumber',
        normalizedName: 'cucumber',
        quantity: 2,
        unit: 'pcs',
        aisle: 'Produce',
        isChecked: true,
        createdAt: now,
        updatedAt: now,
      ),
      GroceryItem(
        id: _newId(),
        name: 'Sourdough Loaf',
        normalizedName: 'sourdough loaf',
        quantity: 1,
        unit: 'pcs',
        aisle: 'Bakery',
        isChecked: false,
        createdAt: now,
        updatedAt: now,
      ),
    ]);
  }
}
