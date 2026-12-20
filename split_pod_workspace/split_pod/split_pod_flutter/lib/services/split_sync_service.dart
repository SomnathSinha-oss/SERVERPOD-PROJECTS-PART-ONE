import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart';
import 'package:split_pod_client/split_pod_client.dart';

import '../controllers/split_pod_controller.dart';
import '../models/split_types.dart';
import '../services/debt_simplifier.dart';
import '../theme/split_theme.dart';

/// Local-first SQLite CRDT controller powered by Serverpod 4.2's
/// `serverpod_offline_sync` engine.
///
/// Architecture:
/// - Opens the local SQLite database via `client.createSyncSession(...)` so
///   every read and write executes immediately offline against local tables.
/// - Watches all 5 synced tables for local/remote changes and keeps an
///   in-memory reactive snapshot ready for instant debt-graph computation.
/// - Runs `client.offlineSync.syncOnce(...)` followed by
///   `client.offlineSync.syncContinuously(...)` with an explicit state machine
///   that always settles cleanly to `Synced` or `Offline` (never hangs on
///   `Syncing`).
/// - On first launch when the local vault is empty (after attempting an initial
///   sync if reachable), seeds a deterministic UUIDv5 demo group (`Goa Trip 2026`)
///   so the Simplified Debt Graph immediately demonstrates Min-Cash-Flow reduction.
class SplitSyncService extends SplitPodController {
  SplitSyncService({
    required this.client,
    required this.authUserId,
    this.userEmail,
    this.syncTimeout = const Duration(seconds: 12),
    this.reconnectDelay = const Duration(seconds: 6),
  });

  final Client client;
  final UuidValue authUserId;
  final String? userEmail;
  final Duration syncTimeout;
  final Duration reconnectDelay;

  static const _uuid = Uuid();

  OfflineSyncDatabaseSession? _session;
  OfflineSyncSubscription? _syncSubscription;
  final List<StreamSubscription<dynamic>> _watchSubscriptions = [];
  Timer? _reconnectTimer;
  Timer? _reloadDebounce;

  bool _disposed = false;
  bool _initialized = false;
  bool _syncInFlight = false;
  bool _fatalSyncError = false;

  SyncConnectionState _syncState = SyncConnectionState.offline;
  DateTime? _lastSyncedAt;
  int _pendingOpsCount = 0;
  String? _syncErrorMessage;

  List<ExpenseGroup> _groups = [];
  final Map<UuidValue, List<GroupMember>> _membersByGroup = {};
  final Map<UuidValue, List<Expense>> _expensesByGroup = {};
  final Map<UuidValue, List<ExpenseSplit>> _splitsByExpense = {};
  final Map<UuidValue, List<Settlement>> _settlementsByGroup = {};
  UuidValue? _selectedGroupId;

  @override
  bool get isInitialized => _initialized;

  @override
  SyncConnectionState get syncState => _syncState;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

  @override
  int get pendingOpsCount => _pendingOpsCount;

  @override
  String? get syncErrorMessage => _syncErrorMessage;

  @override
  String get currentUserName => 'You';

  @override
  List<ExpenseGroup> get groups => List.unmodifiable(_groups);

  @override
  UuidValue? get selectedGroupId => _selectedGroupId;

  @override
  ExpenseGroup? get selectedGroup {
    final targetId = _selectedGroupId;
    if (targetId == null) return null;
    for (final group in _groups) {
      if (group.id == targetId) return group;
    }
    return null;
  }

  /// Opens the local SQLite CRDT database, loads local rows immediately,
  /// attaches reactive table watchers, attempts initial `syncOnce`, seeds the
  /// first-run demo group if empty, and starts continuous CRDT sync.
  Future<void> initialize() async {
    if (_initialized || _disposed) return;

    final dbPath = 'split_pod_${authUserId.uuid}.db';
    final session = await client.createSyncSession(
      dbPath,
      isDebugMode: kDebugMode,
      persistentUserId: authUserId,
    );
    if (_disposed) {
      await session.close();
      return;
    }
    _session = session;

    // Step 1: Load whatever already lives locally (100% offline-first).
    await _reloadAllFromLocalDb();
    _attachTableWatchers(session);
    _initialized = true;
    notifyListeners();

    // Step 2: Run initial syncOnce (with timeout so it never hangs on Syncing).
    await _runInitialSyncAndSeed();
  }

  Future<void> _runInitialSyncAndSeed() async {
    final session = _session;
    if (session == null || _disposed) return;

    // Attempt initial sync first so we don't seed over existing server data.
    final initialOk = await _performSyncOnce(session);

    // First-run demo seeding if the local vault is still completely empty.
    if (_groups.isEmpty && !_disposed) {
      await _seedFirstRunDemoGroup(session);
      await _reloadAllFromLocalDb();
      if (initialOk && !_disposed) {
        await _performSyncOnce(session);
      }
    }

    // Step 3: Start continuous sync stream once initial exchange has settled.
    if (initialOk && !_fatalSyncError && !_disposed) {
      _startContinuousSync(session);
    } else if (!_fatalSyncError && !_disposed) {
      _scheduleReconnect();
    }
  }

  void _attachTableWatchers(OfflineSyncDatabaseSession session) {
    void listenWatch(Stream<dynamic> stream) {
      _watchSubscriptions.add(
        stream.listen(
          (_) => _scheduleReload(),
          onError: (Object error) {
            debugPrint('[SplitSyncService] watch error: $error');
          },
        ),
      );
    }

    listenWatch(ExpenseGroup.db.watch(session));
    listenWatch(GroupMember.db.watch(session));
    listenWatch(Expense.db.watch(session));
    listenWatch(ExpenseSplit.db.watch(session));
    listenWatch(Settlement.db.watch(session));
  }

  void _scheduleReload() {
    if (_disposed) return;
    _reloadDebounce?.cancel();
    _reloadDebounce = Timer(const Duration(milliseconds: 45), () {
      unawaited(_reloadAllFromLocalDb());
    });
  }

  Future<void> _reloadAllFromLocalDb() async {
    final session = _session;
    if (session == null || _disposed) return;

    final groups = await ExpenseGroup.db.find(session)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final members = await GroupMember.db.find(session)
      ..sort((a, b) => a.displayName.compareTo(b.displayName));
    final expenses = await Expense.db.find(session)
      ..sort((a, b) => b.incurredAt.compareTo(a.incurredAt));
    final splits = await ExpenseSplit.db.find(session);
    final settlements = await Settlement.db.find(session)
      ..sort((a, b) => b.settledAt.compareTo(a.settledAt));

    if (_disposed) return;

    final membersByGroup = <UuidValue, List<GroupMember>>{};
    for (final m in members) {
      membersByGroup.putIfAbsent(m.groupId, () => []).add(m);
    }
    // Keep "You" first for clean member chip ordering.
    for (final list in membersByGroup.values) {
      list.sort((a, b) {
        final aYou = a.displayName.toLowerCase() == 'you' ? 0 : 1;
        final bYou = b.displayName.toLowerCase() == 'you' ? 0 : 1;
        if (aYou != bYou) return aYou.compareTo(bYou);
        return a.displayName.compareTo(b.displayName);
      });
    }

    final expensesByGroup = <UuidValue, List<Expense>>{};
    for (final e in expenses) {
      expensesByGroup.putIfAbsent(e.groupId, () => []).add(e);
    }

    final splitsByExpense = <UuidValue, List<ExpenseSplit>>{};
    for (final s in splits) {
      splitsByExpense.putIfAbsent(s.expenseId, () => []).add(s);
    }

    final settlementsByGroup = <UuidValue, List<Settlement>>{};
    for (final st in settlements) {
      settlementsByGroup.putIfAbsent(st.groupId, () => []).add(st);
    }

    _groups = groups;
    _membersByGroup
      ..clear()
      ..addAll(membersByGroup);
    _expensesByGroup
      ..clear()
      ..addAll(expensesByGroup);
    _splitsByExpense
      ..clear()
      ..addAll(splitsByExpense);
    _settlementsByGroup
      ..clear()
      ..addAll(settlementsByGroup);

    // Ensure selected group still exists after deletes/merges.
    if (_selectedGroupId == null ||
        !_groups.any((g) => g.id == _selectedGroupId)) {
      _selectedGroupId = _groups.isNotEmpty ? _groups.first.id : null;
    }

    notifyListeners();
  }

  // ─── Sync State Machine ────────────────────────────────────────────────────

  Future<bool> _performSyncOnce(OfflineSyncDatabaseSession session) async {
    if (_syncInFlight || _disposed || _fatalSyncError) return false;

    _syncInFlight = true;
    _setSyncState(SyncConnectionState.syncing);
    try {
      await client.offlineSync
          .syncOnce(
            session,
            onMergeSuccess: _handleMergeEvent,
          )
          .timeout(syncTimeout);

      if (_disposed) return false;
      _pendingOpsCount = 0;
      _lastSyncedAt = DateTime.now();
      _syncErrorMessage = null;
      _setSyncState(SyncConnectionState.synced);
      return true;
    } on OfflineSyncTablesHashMismatchException catch (e) {
      _fatalSyncError = true;
      _syncErrorMessage = 'Schema mismatch with server: $e';
      debugPrint('[SplitSyncService] fatal hash mismatch: $e');
      _setSyncState(SyncConnectionState.offline);
      return false;
    } on OfflineSyncIntegrityViolationException catch (e) {
      _fatalSyncError = true;
      _syncErrorMessage = 'Sync integrity conflict: $e';
      debugPrint('[SplitSyncService] fatal integrity violation: $e');
      _setSyncState(SyncConnectionState.offline);
      return false;
    } on TimeoutException {
      _syncErrorMessage = 'Sync timed out — continuing offline.';
      _setSyncState(SyncConnectionState.offline);
      return false;
    } catch (e) {
      _syncErrorMessage = 'Offline mode: $e';
      debugPrint('[SplitSyncService] syncOnce failed: $e');
      _setSyncState(SyncConnectionState.offline);
      return false;
    } finally {
      _syncInFlight = false;
    }
  }

  void _startContinuousSync(OfflineSyncDatabaseSession session) {
    if (_disposed || _fatalSyncError || _syncSubscription != null) return;

    _reconnectTimer?.cancel();
    try {
      final sub = client.offlineSync.syncContinuously(
        session,
        onMergeSuccess: _handleMergeEvent,
      );
      _syncSubscription = sub;

      // Once continuous stream is open after a clean syncOnce, stay in Synced.
      _setSyncState(SyncConnectionState.synced);

      unawaited(
        sub.done.then(
          (_) {
            if (_syncSubscription == sub) _syncSubscription = null;
            if (!_disposed && !_fatalSyncError) {
              _setSyncState(SyncConnectionState.offline);
              _scheduleReconnect();
            }
          },
          onError: (Object error) {
            if (_syncSubscription == sub) _syncSubscription = null;
            if (_disposed) return;

            if (error is OfflineSyncTablesHashMismatchException ||
                error is OfflineSyncIntegrityViolationException) {
              _fatalSyncError = true;
              _syncErrorMessage = error.toString();
              _setSyncState(SyncConnectionState.offline);
              return;
            }

            _syncErrorMessage = 'Disconnected — retrying shortly.';
            debugPrint('[SplitSyncService] continuous sync closed: $error');
            _setSyncState(SyncConnectionState.offline);
            _scheduleReconnect();
          },
        ),
      );
    } catch (e) {
      _syncSubscription = null;
      _syncErrorMessage = 'Offline mode: $e';
      _setSyncState(SyncConnectionState.offline);
      _scheduleReconnect();
    }
  }

  void _handleMergeEvent(dynamic event) {
    if (_disposed) return;
    if (event is OfflineSyncReceivedMerge) {
      _lastSyncedAt = DateTime.now();
      _syncErrorMessage = null;
      _scheduleReload();
      if (_syncState != SyncConnectionState.synced && !_syncInFlight) {
        _setSyncState(SyncConnectionState.synced);
      }
    } else if (event is OfflineSyncSentMerge) {
      _pendingOpsCount = 0;
      _lastSyncedAt = DateTime.now();
      _syncErrorMessage = null;
      if (!_syncInFlight) {
        _setSyncState(SyncConnectionState.synced);
      }
    }
  }

  void _scheduleReconnect() {
    if (_disposed || _fatalSyncError) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(reconnectDelay, () async {
      final session = _session;
      if (session == null || _disposed || _fatalSyncError) return;
      final ok = await _performSyncOnce(session);
      if (ok && !_disposed && !_fatalSyncError) {
        _startContinuousSync(session);
      } else {
        _scheduleReconnect();
      }
    });
  }

  void _setSyncState(SyncConnectionState next) {
    if (_syncState == next || _disposed) return;
    _syncState = next;
    notifyListeners();
  }

  void _recordLocalMutation() {
    // If continuous sync is active, stay optimistic on Synced/queued briefly;
    // otherwise bump pending count in Offline so the pill clearly shows queued ops.
    if (_syncSubscription == null) {
      _pendingOpsCount++;
      if (_syncState == SyncConnectionState.synced) {
        _syncState = SyncConnectionState.offline;
      }
    } else {
      _pendingOpsCount++;
    }
  }

  @override
  Future<void> triggerSync() async {
    final session = _session;
    if (session == null || _disposed) return;
    _reconnectTimer?.cancel();

    final ok = await _performSyncOnce(session);
    if (ok && _syncSubscription == null && !_fatalSyncError && !_disposed) {
      _startContinuousSync(session);
    } else if (!ok && !_fatalSyncError && !_disposed) {
      _scheduleReconnect();
    }
  }

  // ─── Read API ──────────────────────────────────────────────────────────────

  @override
  List<GroupMember> membersForGroup(UuidValue groupId) =>
      List.unmodifiable(_membersByGroup[groupId] ?? const []);

  @override
  GroupMember? activeMemberForGroup(UuidValue groupId) {
    final members = _membersByGroup[groupId];
    if (members == null || members.isEmpty) return null;
    for (final member in members) {
      if (member.displayName.toLowerCase() == currentUserName.toLowerCase()) {
        return member;
      }
    }
    return members.first;
  }

  @override
  List<Expense> expensesForGroup(UuidValue groupId) {
    final list = [...?_expensesByGroup[groupId]];
    list.sort((a, b) => b.incurredAt.compareTo(a.incurredAt));
    return list;
  }

  @override
  List<ExpenseSplit> splitsForExpense(UuidValue expenseId) =>
      List.unmodifiable(_splitsByExpense[expenseId] ?? const []);

  @override
  List<Settlement> settlementsForGroup(UuidValue groupId) {
    final list = [...?_settlementsByGroup[groupId]];
    list.sort((a, b) => b.settledAt.compareTo(a.settledAt));
    return list;
  }

  @override
  List<FeedEntry> feedForGroup(UuidValue groupId) {
    final entries = <FeedEntry>[
      for (final expense in _expensesByGroup[groupId] ?? const <Expense>[])
        ExpenseFeedEntry(
          expense: expense,
          splits: expense.id == null
              ? const []
              : (_splitsByExpense[expense.id!] ?? const []),
        ),
      for (final settlement
          in _settlementsByGroup[groupId] ?? const <Settlement>[])
        SettlementFeedEntry(settlement),
    ];
    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return entries;
  }

  @override
  GroupBalanceSummary balanceSummaryForGroup(UuidValue groupId) {
    final members = _membersByGroup[groupId] ?? const [];
    final expenses = _expensesByGroup[groupId] ?? const [];
    final settlements = _settlementsByGroup[groupId] ?? const [];
    final activeMember = activeMemberForGroup(groupId);

    return DebtSimplifier.computeGroupSummary(
      members: members,
      expenses: expenses,
      splitsByExpenseId: _splitsByExpense,
      settlements: settlements,
      activeMemberId: activeMember?.id,
    );
  }

  @override
  OverallBalanceSummary get overallBalanceSummary {
    var owedToYou = 0;
    var youOwe = 0;
    for (final group in _groups) {
      final id = group.id;
      if (id == null) continue;
      final net = balanceSummaryForGroup(id).activeMemberNetCents;
      if (net > 0) {
        owedToYou += net;
      } else if (net < 0) {
        youOwe += -net;
      }
    }
    return OverallBalanceSummary(
      totalOwedToYouCents: owedToYou,
      totalYouOweCents: youOwe,
    );
  }

  @override
  void selectGroup(UuidValue groupId) {
    if (_selectedGroupId == groupId) return;
    _selectedGroupId = groupId;
    notifyListeners();
  }

  // ─── Offline-First CRUD Writes ─────────────────────────────────────────────

  OfflineSyncDatabaseSession _requireSession() {
    final session = _session;
    if (session == null) {
      throw StateError('SplitSyncService is not initialized yet.');
    }
    return session;
  }

  @override
  Future<ExpenseGroup> createGroup({
    required String name,
    required String currencyCode,
    String? iconName,
    List<String> initialMemberNames = const [],
  }) async {
    final session = _requireSession();
    final now = DateTime.now().toUtc();
    final groupId = _uuid.v7obj();

    final group = await session.db.transaction((tx) async {
      final inserted = await ExpenseGroup.db.insertRow(
        session,
        ExpenseGroup(
          id: groupId,
          name: name.trim(),
          currencyCode: currencyCode,
          iconName: iconName ?? 'beach',
          createdAt: now,
          updatedAt: now,
        ),
        transaction: tx,
      );

      final names = <String>[
        currentUserName,
        ...initialMemberNames
            .map((n) => n.trim())
            .where((n) => n.isNotEmpty && n.toLowerCase() != 'you'),
      ];
      final seen = <String>{};
      var colorIdx = 0;
      for (final rawName in names) {
        final key = rawName.toLowerCase();
        if (!seen.add(key)) continue;
        final color = SplitColors
            .avatarPalette[colorIdx % SplitColors.avatarPalette.length];
        colorIdx++;
        await GroupMember.db.insertRow(
          session,
          GroupMember(
            id: _uuid.v7obj(),
            groupId: groupId,
            displayName: rawName,
            email: colorIdx == 1 ? userEmail : null,
            avatarColorHex: colorToHex(color),
          ),
          transaction: tx,
        );
      }

      return inserted;
    });

    _selectedGroupId = group.id;
    _recordLocalMutation();
    await _reloadAllFromLocalDb();
    return group;
  }

  @override
  Future<void> deleteGroup(UuidValue groupId) async {
    final session = _requireSession();
    await ExpenseGroup.db.deleteWhere(
      session,
      where: (t) => t.id.equals(groupId),
    );
    _recordLocalMutation();
    await _reloadAllFromLocalDb();
  }

  @override
  Future<GroupMember> addMember({
    required UuidValue groupId,
    required String displayName,
    String? email,
    String? avatarColorHex,
  }) async {
    final session = _requireSession();
    final existingCount = _membersByGroup[groupId]?.length ?? 0;
    final chosenHex =
        avatarColorHex ??
        colorToHex(
          SplitColors.avatarPalette[existingCount %
              SplitColors.avatarPalette.length],
        );

    final member = await GroupMember.db.insertRow(
      session,
      GroupMember(
        id: _uuid.v7obj(),
        groupId: groupId,
        displayName: displayName.trim(),
        email: email?.trim().isEmpty == true ? null : email?.trim(),
        avatarColorHex: chosenHex,
      ),
    );

    _recordLocalMutation();
    await _reloadAllFromLocalDb();
    return member;
  }

  @override
  Future<void> removeMember(UuidValue memberId) async {
    final session = _requireSession();
    await GroupMember.db.deleteWhere(
      session,
      where: (t) => t.id.equals(memberId),
    );
    _recordLocalMutation();
    await _reloadAllFromLocalDb();
  }

  @override
  Future<Expense> saveExpense({
    UuidValue? expenseId,
    required UuidValue groupId,
    required UuidValue paidByMemberId,
    required String title,
    required int amountCents,
    required String category,
    required SplitMode splitMode,
    required List<SplitDraftInput> splits,
    required DateTime incurredAt,
    String? receiptNote,
    String? receiptImageBase64,
  }) async {
    final session = _requireSession();
    final now = DateTime.now().toUtc();
    final id = expenseId ?? _uuid.v7obj();
    final normalizedNote = receiptNote?.trim().isEmpty == true
        ? null
        : receiptNote?.trim();
    final normalizedImage = receiptImageBase64?.trim().isEmpty == true
        ? null
        : receiptImageBase64?.trim();

    final savedExpense = await session.db.transaction((tx) async {
      final existing = expenseId == null
          ? null
          : await Expense.db.findById(session, expenseId, transaction: tx);

      final Expense result;
      if (existing == null) {
        result = await Expense.db.insertRow(
          session,
          Expense(
            id: id,
            groupId: groupId,
            paidByMemberId: paidByMemberId,
            title: title.trim(),
            amountCents: amountCents,
            category: category,
            splitType: splitMode.storageKey,
            receiptNote: normalizedNote,
            receiptImageBase64: normalizedImage,
            incurredAt: incurredAt.toUtc(),
            createdAt: now,
            updatedAt: now,
          ),
          transaction: tx,
        );
      } else {
        // Narrow column updates to preserve CRDT LWW merge accuracy.
        result = await Expense.db.updateRow(
          session,
          existing.copyWith(
            paidByMemberId: paidByMemberId,
            title: title.trim(),
            amountCents: amountCents,
            category: category,
            splitType: splitMode.storageKey,
            receiptNote: normalizedNote,
            receiptImageBase64: normalizedImage,
            incurredAt: incurredAt.toUtc(),
            updatedAt: now,
          ),
          columns: (t) => [
            t.paidByMemberId,
            t.title,
            t.amountCents,
            t.category,
            t.splitType,
            t.receiptNote,
            t.receiptImageBase64,
            t.incurredAt,
            t.updatedAt,
          ],
          transaction: tx,
        );
      }

      // Sync ExpenseSplit rows atomically using deterministic UUIDv5 join IDs.
      final existingSplits = await ExpenseSplit.db.find(
        session,
        where: (t) => t.expenseId.equals(id),
        transaction: tx,
      );
      final desiredIds = <UuidValue>{
        for (final s in splits) expenseSplitId(id, s.memberId),
      };

      for (final oldSplit in existingSplits) {
        if (oldSplit.id != null && !desiredIds.contains(oldSplit.id!)) {
          await ExpenseSplit.db.deleteWhere(
            session,
            where: (t) => t.id.equals(oldSplit.id!),
            transaction: tx,
          );
        }
      }

      final existingById = <UuidValue, ExpenseSplit>{
        for (final s in existingSplits)
          if (s.id != null) s.id!: s,
      };

      for (final draft in splits) {
        final splitId = expenseSplitId(id, draft.memberId);
        final prev = existingById[splitId];
        if (prev == null) {
          await ExpenseSplit.db.insertRow(
            session,
            ExpenseSplit(
              id: splitId,
              expenseId: id,
              memberId: draft.memberId,
              owedCents: draft.owedCents,
              shareValue: draft.shareValue,
            ),
            transaction: tx,
          );
        } else if (prev.owedCents != draft.owedCents ||
            prev.shareValue != draft.shareValue) {
          await ExpenseSplit.db.updateRow(
            session,
            prev.copyWith(
              owedCents: draft.owedCents,
              shareValue: draft.shareValue,
            ),
            columns: (t) => [t.owedCents, t.shareValue],
            transaction: tx,
          );
        }
      }

      // Touch group's updatedAt column only.
      await ExpenseGroup.db.updateById(
        session,
        groupId,
        columnValues: (t) => [t.updatedAt(now)],
        transaction: tx,
      );

      return result;
    });

    _recordLocalMutation();
    await _reloadAllFromLocalDb();
    return savedExpense;
  }

  @override
  Future<void> deleteExpense(UuidValue expenseId) async {
    final session = _requireSession();
    await Expense.db.deleteWhere(
      session,
      where: (t) => t.id.equals(expenseId),
    );
    _recordLocalMutation();
    await _reloadAllFromLocalDb();
  }

  @override
  Future<Settlement> recordSettlement({
    required UuidValue groupId,
    required UuidValue fromMemberId,
    required UuidValue toMemberId,
    required int amountCents,
    String? note,
    DateTime? settledAt,
  }) async {
    final session = _requireSession();
    final settlement = await Settlement.db.insertRow(
      session,
      Settlement(
        id: _uuid.v7obj(),
        groupId: groupId,
        fromMemberId: fromMemberId,
        toMemberId: toMemberId,
        amountCents: amountCents,
        note: note?.trim().isEmpty == true ? null : note?.trim(),
        settledAt: (settledAt ?? DateTime.now()).toUtc(),
      ),
    );

    _recordLocalMutation();
    await _reloadAllFromLocalDb();
    return settlement;
  }

  // ─── Deterministic First-Run Demo Group Seeding ────────────────────────────

  Future<void> _seedFirstRunDemoGroup(
    OfflineSyncDatabaseSession session,
  ) async {
    final ns = authUserId.uuid;
    UuidValue seedId(String key) => _uuid.v5obj(ns, 'splitpod-demo:$key');

    final now = DateTime.now().toUtc();
    final groupId = seedId('group:goa-2026');
    final youId = seedId('member:you');
    final aaravId = seedId('member:aarav');
    final meeraId = seedId('member:meera');
    final rohanId = seedId('member:rohan');

    await session.db.transaction((tx) async {
      await ExpenseGroup.db.insertRow(
        session,
        ExpenseGroup(
          id: groupId,
          name: 'Goa Trip 2026',
          currencyCode: 'INR',
          iconName: 'beach',
          createdAt: now.subtract(const Duration(days: 4)),
          updatedAt: now,
        ),
        transaction: tx,
      );

      final demoMembers = [
        GroupMember(
          id: youId,
          groupId: groupId,
          displayName: 'You',
          email: userEmail,
          avatarColorHex: '#00FF66',
        ),
        GroupMember(
          id: aaravId,
          groupId: groupId,
          displayName: 'Aarav',
          email: 'aarav@splitpod.dev',
          avatarColorHex: '#38BDF8',
        ),
        GroupMember(
          id: meeraId,
          groupId: groupId,
          displayName: 'Meera',
          email: 'meera@splitpod.dev',
          avatarColorHex: '#A78BFA',
        ),
        GroupMember(
          id: rohanId,
          groupId: groupId,
          displayName: 'Rohan',
          email: 'rohan@splitpod.dev',
          avatarColorHex: '#FFB020',
        ),
      ];
      for (final member in demoMembers) {
        await GroupMember.db.insertRow(session, member, transaction: tx);
      }

      final allIds = [youId, aaravId, meeraId, rohanId];

      Future<void> insertDemoExpense({
        required String key,
        required UuidValue payerId,
        required String title,
        required int amountCents,
        required String category,
        required SplitMode mode,
        required Map<UuidValue, int> owedMap,
        Map<UuidValue, double>? shareMap,
        String? note,
        required DateTime when,
      }) async {
        final expId = seedId('expense:$key');
        await Expense.db.insertRow(
          session,
          Expense(
            id: expId,
            groupId: groupId,
            paidByMemberId: payerId,
            title: title,
            amountCents: amountCents,
            category: category,
            splitType: mode.storageKey,
            receiptNote: note,
            incurredAt: when,
            createdAt: when,
            updatedAt: when,
          ),
          transaction: tx,
        );
        for (final entry in owedMap.entries) {
          await ExpenseSplit.db.insertRow(
            session,
            ExpenseSplit(
              id: expenseSplitId(expId, entry.key),
              expenseId: expId,
              memberId: entry.key,
              owedCents: entry.value,
              shareValue: shareMap?[entry.key],
            ),
            transaction: tx,
          );
        }
      }

      // 4 interconnected expenses across 4 members so Min-Cash-Flow collapses
      // 12 raw pairwise debts down to at most 3 transfers.
      await insertDemoExpense(
        key: 'villa',
        payerId: youId,
        title: 'Sea Breeze Villa (3 nights)',
        amountCents: 2400000,
        category: 'stay',
        mode: SplitMode.equal,
        owedMap: DebtSimplifier.allocateEqual(2400000, allIds),
        note:
            'Booking Ref #SB-8821\n• Villa Base Rate: ₹21,600.00\n• GST: ₹2,400.00',
        when: now.subtract(const Duration(days: 3)),
      );
      await insertDemoExpense(
        key: 'dinner',
        payerId: aaravId,
        title: 'Thalassa Sunset Dinner',
        amountCents: 684000,
        category: 'food',
        mode: SplitMode.percentage,
        owedMap: DebtSimplifier.allocatePercentages(684000, {
          youId: 25,
          aaravId: 30,
          meeraId: 20,
          rohanId: 25,
        }),
        shareMap: {youId: 25, aaravId: 30, meeraId: 20, rohanId: 25},
        note:
            '• Mezze Platter x2: ₹1,840\n• Wood-fired Pizzas x2: ₹1,620\n• Drinks: ₹2,780\n• Service Charge: ₹600',
        when: now.subtract(const Duration(days: 2)),
      );
      await insertDemoExpense(
        key: 'scooters',
        payerId: meeraId,
        title: 'Scooter Rentals & Fuel',
        amountCents: 360000,
        category: 'transport',
        mode: SplitMode.equal,
        owedMap: DebtSimplifier.allocateEqual(360000, allIds),
        when: now.subtract(const Duration(days: 1)),
      );
      await insertDemoExpense(
        key: 'brunch',
        payerId: rohanId,
        title: 'Artjuna Beach Brunch',
        amountCents: 245000,
        category: 'food',
        mode: SplitMode.exact,
        owedMap: {
          youId: 65000,
          aaravId: 70000,
          meeraId: 50000,
          rohanId: 60000,
        },
        note: 'Cafe bill #204 — logged offline at Anjuna Beach.',
        when: now.subtract(const Duration(hours: 6)),
      );
    });
  }

  // ─── Cleanup ───────────────────────────────────────────────────────────────

  @override
  void dispose() {
    _disposed = true;
    _reconnectTimer?.cancel();
    _reloadDebounce?.cancel();
    unawaited(_shutdownAsync());
    super.dispose();
  }

  Future<void> _shutdownAsync() async {
    for (final sub in _watchSubscriptions) {
      await sub.cancel();
    }
    _watchSubscriptions.clear();
    // Per Serverpod offline-sync lifecycle: cancel sync BEFORE closing DB.
    final syncSub = _syncSubscription;
    _syncSubscription = null;
    if (syncSub != null) {
      await syncSub.cancel();
    }
    final session = _session;
    _session = null;
    if (session != null) {
      await session.close();
    }
  }
}
