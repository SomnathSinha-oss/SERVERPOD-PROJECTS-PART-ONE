import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:habit_pod_client/habit_pod_client.dart';
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart';

import 'streak_engine.dart';

/// Connectivity and CRDT replication state displayed in the Sync Status Pill.
enum SyncStatus { offline, syncing, synced }

/// Immutable form payload for creating or updating a [Habit].
@immutable
class HabitFormData {
  const HabitFormData({
    required this.title,
    this.description,
    required this.category,
    required this.colorHex,
    required this.scheduleType,
    required this.targetPerPeriod,
    this.targetWeekdays,
    required this.freezeAllowancePerMonth,
    this.isArchived = false,
  });

  final String title;
  final String? description;
  final String category;
  final String colorHex;
  final String scheduleType;
  final int targetPerPeriod;
  final String? targetWeekdays;
  final int freezeAllowancePerMonth;
  final bool isArchived;
}

/// Snapshot emitted by [HabitSyncService] whenever local SQLite state changes.
@immutable
class HabitVaultSnapshot {
  const HabitVaultSnapshot({
    required this.habits,
    required this.checkInsByHabit,
    required this.milestonesByHabit,
  });

  static const HabitVaultSnapshot empty = HabitVaultSnapshot(
    habits: <Habit>[],
    checkInsByHabit: <UuidValue, Map<String, HabitCheckIn>>{},
    milestonesByHabit: <UuidValue, List<HabitMilestone>>{},
  );

  final List<Habit> habits;
  final Map<UuidValue, Map<String, HabitCheckIn>> checkInsByHabit;
  final Map<UuidValue, List<HabitMilestone>> milestonesByHabit;
}

/// Local-first SQLite CRDT session, ORM CRUD layer, first-run demo seeder,
/// and continuous Serverpod 4.2 offline-sync state machine.
class HabitSyncService extends ChangeNotifier {
  HabitSyncService({
    required this.client,
    required this.userId,
    String? databasePath,
  }) : databasePath = databasePath ?? 'habit_pod_${userId.uuid}.db';

  final Client client;
  final UuidValue userId;
  final String databasePath;

  static const Uuid _uuid = Uuid();
  static const List<Duration> _reconnectBackoff = <Duration>[
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 20),
    Duration(seconds: 30),
  ];

  OfflineSyncDatabaseSession? _session;
  OfflineSyncSubscription? _syncSubscription;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _isInitializing = false;
  bool _isDisposed = false;
  bool _isSyncLoopActive = false;

  StreamSubscription<List<Habit>>? _habitsSub;
  StreamSubscription<List<HabitCheckIn>>? _checkInsSub;
  StreamSubscription<List<HabitMilestone>>? _milestonesSub;

  List<Habit> _habits = <Habit>[];
  List<HabitCheckIn> _checkIns = <HabitCheckIn>[];
  List<HabitMilestone> _milestones = <HabitMilestone>[];

  SyncStatus _syncStatus = SyncStatus.offline;
  String? _syncError;
  DateTime? _lastSyncedAt;
  HabitVaultSnapshot _snapshot = HabitVaultSnapshot.empty;

  bool get isReady => _session != null;
  SyncStatus get syncStatus => _syncStatus;
  String? get syncError => _syncError;
  DateTime? get lastSyncedAt => _lastSyncedAt;
  HabitVaultSnapshot get snapshot => _snapshot;

  /// Deterministic UUIDv5 for a `(habitId, dateKey)` check-in so two offline
  /// devices logging the same date converge to a single row without conflict.
  static UuidValue checkInIdFor(UuidValue habitId, String dateKey) =>
      _uuid.v5obj(habitId.uuid, 'checkin:$dateKey');

  /// Deterministic UUIDv5 for a `(habitId, milestoneType)` achievement row.
  static UuidValue milestoneIdFor(UuidValue habitId, String milestoneType) =>
      _uuid.v5obj(habitId.uuid, 'milestone:$milestoneType');

  /// Opens the local SQLite CRDT database immediately, seeds demo data if empty,
  /// attaches reactive `watch()` streams, and kicks off background sync.
  Future<void> initialize() async {
    if (_session != null || _isInitializing || _isDisposed) return;
    _isInitializing = true;

    try {
      final session = await client.createSyncSession(
        databasePath,
        isDebugMode: kDebugMode,
        persistentUserId: userId,
      );
      if (_isDisposed) {
        await session.close();
        return;
      }
      _session = session;

      await _seedIfEmpty(session);
      await _reloadAll(session);
      _attachWatchers(session);

      // Start sync without blocking local offline rendering.
      unawaited(startSync());
    } catch (e, st) {
      debugPrint(
        '[HabitSyncService] Failed to initialize SQLite vault: $e\n$st',
      );
      _setSyncState(SyncStatus.offline, error: e.toString());
    } finally {
      _isInitializing = false;
    }
  }

  /// Runs `syncOnce` first (guaranteeing deterministic transition to `synced`
  /// instead of hanging on `syncing`), then transitions into continuous sync.
  Future<void> startSync({bool manual = false}) async {
    final session = _session;
    if (session == null || _isDisposed) return;

    if (manual) {
      _reconnectAttempt = 0;
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      await _cancelContinuousSync();
    }

    if (_isSyncLoopActive) return;
    _isSyncLoopActive = true;
    _setSyncState(SyncStatus.syncing, clearError: true);

    try {
      // Initial handshake + catch-up exchange. Once this completes, we know
      // the server accepted our state and we can immediately show Synced.
      await client.offlineSync.syncOnce(
        session,
        onMergeSuccess: _handleMergeSuccess,
      );

      if (_isDisposed || _session != session) return;
      _reconnectAttempt = 0;
      _lastSyncedAt = DateTime.now();
      _setSyncState(SyncStatus.synced, clearError: true);

      // Maintain live bidirectional CRDT replication.
      final sub = client.offlineSync.syncContinuously(
        session,
        onMergeSuccess: _handleMergeSuccess,
      );
      _syncSubscription = sub;

      unawaited(_watchContinuousSubscription(sub, session));
    } catch (e) {
      if (_isDisposed || _session != session) return;
      _handleSyncFailure(e);
    } finally {
      _isSyncLoopActive = false;
    }
  }

  Future<void> _watchContinuousSubscription(
    OfflineSyncSubscription sub,
    OfflineSyncDatabaseSession session,
  ) async {
    try {
      await sub.done;
      if (_isDisposed || _syncSubscription != sub || _session != session) {
        return;
      }
      _syncSubscription = null;
      // Remote stream closed unexpectedly — drop to Offline and schedule retry.
      _setSyncState(SyncStatus.offline);
      _scheduleReconnect();
    } catch (e) {
      if (_isDisposed || _syncSubscription != sub || _session != session) {
        return;
      }
      _syncSubscription = null;
      _handleSyncFailure(e);
    }
  }

  void _handleSyncFailure(Object error) {
    final isFatal =
        error is OfflineSyncTablesHashMismatchException ||
        error is OfflineSyncIntegrityViolationException;

    debugPrint('[HabitSyncService] Sync paused ($error)');
    _setSyncState(SyncStatus.offline, error: error.toString());

    if (!isFatal) {
      _scheduleReconnect();
    }
  }

  void _handleMergeSuccess(Object event) {
    if (_isDisposed) return;
    _lastSyncedAt = DateTime.now();
    if (_syncStatus != SyncStatus.synced) {
      _setSyncState(SyncStatus.synced, clearError: true);
    }
  }

  void _scheduleReconnect() {
    if (_isDisposed || _session == null) return;
    if (_reconnectTimer?.isActive ?? false) return;
    final delay =
        _reconnectBackoff[math.min(
          _reconnectAttempt,
          _reconnectBackoff.length - 1,
        )];
    _reconnectAttempt++;
    _reconnectTimer = Timer(delay, () {
      _reconnectTimer = null;
      if (!_isDisposed && _session != null) {
        unawaited(startSync());
      }
    });
  }

  Future<void> _cancelContinuousSync() async {
    final sub = _syncSubscription;
    _syncSubscription = null;
    if (sub != null) {
      await sub.cancel();
    }
  }

  void _setSyncState(
    SyncStatus status, {
    String? error,
    bool clearError = false,
  }) {
    var changed = _syncStatus != status;
    _syncStatus = status;
    if (clearError && _syncError != null) {
      _syncError = null;
      changed = true;
    } else if (error != null && _syncError != error) {
      _syncError = error;
      changed = true;
    }
    if (changed && !_isDisposed) {
      notifyListeners();
    }
  }

  void _attachWatchers(OfflineSyncDatabaseSession session) {
    _habitsSub = Habit.db.watch(session, orderBy: (t) => t.sortOrder).listen(
      (rows) {
        _habits = rows;
        _rebuildSnapshot();
      },
      onError: (Object e) => debugPrint('[HabitSyncService] habit watch: $e'),
    );

    _checkInsSub = HabitCheckIn.db.watch(session).listen(
      (rows) {
        _checkIns = rows;
        _rebuildSnapshot();
      },
      onError: (Object e) =>
          debugPrint('[HabitSyncService] check-in watch: $e'),
    );

    _milestonesSub = HabitMilestone.db.watch(session).listen(
      (rows) {
        _milestones = rows;
        _rebuildSnapshot();
      },
      onError: (Object e) =>
          debugPrint('[HabitSyncService] milestone watch: $e'),
    );
  }

  Future<void> _reloadAll(OfflineSyncDatabaseSession session) async {
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      Habit.db.find(session, orderBy: (t) => t.sortOrder),
      HabitCheckIn.db.find(session),
      HabitMilestone.db.find(session),
    ]);
    _habits = results[0] as List<Habit>;
    _checkIns = results[1] as List<HabitCheckIn>;
    _milestones = results[2] as List<HabitMilestone>;
    _rebuildSnapshot();
  }

  void _rebuildSnapshot() {
    final checkInsByHabit = <UuidValue, Map<String, HabitCheckIn>>{};
    for (final c in _checkIns) {
      checkInsByHabit.putIfAbsent(
        c.habitId,
        () => <String, HabitCheckIn>{},
      )[c.dateKey] = c;
    }

    final milestonesByHabit = <UuidValue, List<HabitMilestone>>{};
    for (final m in _milestones) {
      milestonesByHabit.putIfAbsent(m.habitId, () => <HabitMilestone>[]).add(m);
    }

    _snapshot = HabitVaultSnapshot(
      habits: List<Habit>.unmodifiable(_habits),
      checkInsByHabit: checkInsByHabit,
      milestonesByHabit: milestonesByHabit,
    );
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  OfflineSyncDatabaseSession _requireSession() {
    final s = _session;
    if (s == null) {
      throw StateError('HabitSyncService session is not initialized yet.');
    }
    return s;
  }

  // ---------------------------------------------------------------------------
  // Offline-First CRUD (Column-narrowed CRDT writes)
  // ---------------------------------------------------------------------------

  Future<Habit> createHabit(HabitFormData data) async {
    final session = _requireSession();
    final now = DateTime.now().toUtc();
    final habit = Habit(
      id: _uuid.v7obj(),
      title: data.title.trim(),
      description: _nullIfEmpty(data.description),
      category: data.category,
      colorHex: data.colorHex,
      scheduleType: data.scheduleType,
      targetPerPeriod: data.targetPerPeriod,
      targetWeekdays: data.scheduleType == HabitScheduleType.specificDays
          ? data.targetWeekdays
          : null,
      freezeAllowancePerMonth: data.freezeAllowancePerMonth,
      isArchived: false,
      sortOrder: _habits.length,
      createdAt: now,
      updatedAt: now,
    );
    final inserted = await Habit.db.insertRow(session, habit);
    return inserted;
  }

  Future<void> updateHabit(UuidValue habitId, HabitFormData data) async {
    final session = _requireSession();
    final existing = await Habit.db.findById(session, habitId);
    if (existing == null) return;

    final updated = existing.copyWith(
      title: data.title.trim(),
      description: _nullIfEmpty(data.description),
      category: data.category,
      colorHex: data.colorHex,
      scheduleType: data.scheduleType,
      targetPerPeriod: data.targetPerPeriod,
      targetWeekdays: data.scheduleType == HabitScheduleType.specificDays
          ? data.targetWeekdays
          : null,
      freezeAllowancePerMonth: data.freezeAllowancePerMonth,
      isArchived: data.isArchived,
      updatedAt: DateTime.now().toUtc(),
    );

    await Habit.db.updateRow(
      session,
      updated,
      columns: (t) => [
        t.title,
        t.description,
        t.category,
        t.colorHex,
        t.scheduleType,
        t.targetPerPeriod,
        t.targetWeekdays,
        t.freezeAllowancePerMonth,
        t.isArchived,
        t.updatedAt,
      ],
    );
    await _syncMilestonesForHabit(session, updated);
  }

  Future<void> toggleArchiveHabit(UuidValue habitId) async {
    final session = _requireSession();
    final existing = await Habit.db.findById(session, habitId);
    if (existing == null) return;

    await Habit.db.updateRow(
      session,
      existing.copyWith(
        isArchived: !existing.isArchived,
        updatedAt: DateTime.now().toUtc(),
      ),
      columns: (t) => [t.isArchived, t.updatedAt],
    );
  }

  Future<void> deleteHabit(UuidValue habitId) async {
    final session = _requireSession();
    final existing = await Habit.db.findById(session, habitId);
    if (existing == null) return;
    await Habit.db.deleteRow(session, existing);
  }

  Future<void> toggleCheckIn(UuidValue habitId, String dateKey) async {
    final session = _requireSession();
    if (dateKey.compareTo(CalendarDateKey.todayKey()) > 0) return;

    final habit = await Habit.db.findById(session, habitId);
    if (habit == null) return;

    final target = CalendarDateKey.dailyTarget(habit);
    final id = checkInIdFor(habitId, dateKey);
    final existing = await HabitCheckIn.db.findById(session, id);
    final now = DateTime.now().toUtc();

    if (existing == null) {
      await HabitCheckIn.db.insertRow(
        session,
        HabitCheckIn(
          id: id,
          habitId: habitId,
          dateKey: dateKey,
          completedCount: target,
          isFrozen: false,
          loggedAt: now,
        ),
      );
    } else {
      final nextCount = existing.completedCount >= target ? 0 : target;
      await HabitCheckIn.db.updateRow(
        session,
        existing.copyWith(
          completedCount: nextCount,
          isFrozen: false,
          loggedAt: now,
        ),
        columns: (t) => [t.completedCount, t.isFrozen, t.loggedAt],
      );
    }

    await _syncMilestonesForHabit(session, habit);
  }

  Future<void> incrementCheckIn(UuidValue habitId, String dateKey) async {
    final session = _requireSession();
    if (dateKey.compareTo(CalendarDateKey.todayKey()) > 0) return;

    final habit = await Habit.db.findById(session, habitId);
    if (habit == null) return;

    final maxCap = math.max(10, CalendarDateKey.dailyTarget(habit) * 2);
    final id = checkInIdFor(habitId, dateKey);
    final existing = await HabitCheckIn.db.findById(session, id);
    final now = DateTime.now().toUtc();

    if (existing == null) {
      await HabitCheckIn.db.insertRow(
        session,
        HabitCheckIn(
          id: id,
          habitId: habitId,
          dateKey: dateKey,
          completedCount: 1,
          isFrozen: false,
          loggedAt: now,
        ),
      );
    } else {
      await HabitCheckIn.db.updateRow(
        session,
        existing.copyWith(
          completedCount: math.min(maxCap, existing.completedCount + 1),
          isFrozen: false,
          loggedAt: now,
        ),
        columns: (t) => [t.completedCount, t.isFrozen, t.loggedAt],
      );
    }

    await _syncMilestonesForHabit(session, habit);
  }

  Future<void> decrementCheckIn(UuidValue habitId, String dateKey) async {
    final session = _requireSession();
    final id = checkInIdFor(habitId, dateKey);
    final existing = await HabitCheckIn.db.findById(session, id);
    if (existing == null || existing.completedCount <= 0) return;

    await HabitCheckIn.db.updateRow(
      session,
      existing.copyWith(
        completedCount: existing.completedCount - 1,
        loggedAt: DateTime.now().toUtc(),
      ),
      columns: (t) => [t.completedCount, t.loggedAt],
    );
  }

  Future<void> toggleFreeze(UuidValue habitId, String dateKey) async {
    final session = _requireSession();
    if (dateKey.compareTo(CalendarDateKey.todayKey()) > 0) return;

    final habit = await Habit.db.findById(session, habitId);
    if (habit == null) return;

    final id = checkInIdFor(habitId, dateKey);
    final existing = await HabitCheckIn.db.findById(session, id);
    final now = DateTime.now().toUtc();

    if (existing != null && existing.isFrozen) {
      await HabitCheckIn.db.updateRow(
        session,
        existing.copyWith(isFrozen: false, loggedAt: now),
        columns: (t) => [t.isFrozen, t.loggedAt],
      );
      return;
    }

    final rows = await HabitCheckIn.db.find(
      session,
      where: (t) => t.habitId.equals(habitId),
    );
    final byDate = <String, HabitCheckIn>{for (final r in rows) r.dateKey: r};
    final stats = HabitStreakEngine.computeStats(
      habit: habit,
      checkInsByDate: byDate,
      persistedMilestones: const <HabitMilestone>[],
    );
    if (stats.freezesRemaining <= 0) return;

    if (existing == null) {
      await HabitCheckIn.db.insertRow(
        session,
        HabitCheckIn(
          id: id,
          habitId: habitId,
          dateKey: dateKey,
          completedCount: 0,
          isFrozen: true,
          loggedAt: now,
        ),
      );
    } else {
      await HabitCheckIn.db.updateRow(
        session,
        existing.copyWith(
          completedCount: 0,
          isFrozen: true,
          loggedAt: now,
        ),
        columns: (t) => [t.completedCount, t.isFrozen, t.loggedAt],
      );
    }
  }

  Future<void> updateNote(
    UuidValue habitId,
    String dateKey,
    String note,
  ) async {
    final session = _requireSession();
    final trimmed = note.trim();
    final id = checkInIdFor(habitId, dateKey);
    final existing = await HabitCheckIn.db.findById(session, id);
    final now = DateTime.now().toUtc();

    if (existing == null) {
      if (trimmed.isEmpty) return;
      await HabitCheckIn.db.insertRow(
        session,
        HabitCheckIn(
          id: id,
          habitId: habitId,
          dateKey: dateKey,
          completedCount: 0,
          isFrozen: false,
          note: trimmed,
          loggedAt: now,
        ),
      );
    } else {
      await HabitCheckIn.db.updateRow(
        session,
        existing.copyWith(
          note: trimmed.isEmpty ? null : trimmed,
          loggedAt: now,
        ),
        columns: (t) => [t.note, t.loggedAt],
      );
    }
  }

  /// Persists any newly crossed `HabitMilestone` rows using deterministic
  /// UUIDv5 identifiers and `ignoreConflicts: true`.
  Future<void> _syncMilestonesForHabit(
    OfflineSyncDatabaseSession session,
    Habit habit,
  ) async {
    final habitId = habit.id;
    if (habitId == null) return;

    final rows = await HabitCheckIn.db.find(
      session,
      where: (t) => t.habitId.equals(habitId),
    );
    final persisted = await HabitMilestone.db.find(
      session,
      where: (t) => t.habitId.equals(habitId),
    );
    final existingTypes = persisted.map((m) => m.milestoneType).toSet();

    final stats = HabitStreakEngine.computeStats(
      habit: habit,
      checkInsByDate: <String, HabitCheckIn>{
        for (final r in rows) r.dateKey: r,
      },
      persistedMilestones: persisted,
    );

    final toInsert = <HabitMilestone>[];
    final now = DateTime.now().toUtc();
    for (final type in stats.qualifiedMilestoneTypes) {
      if (existingTypes.contains(type)) continue;
      toInsert.add(
        HabitMilestone(
          id: milestoneIdFor(habitId, type),
          habitId: habitId,
          milestoneType: type,
          achievedAt: now,
        ),
      );
    }
    if (toInsert.isNotEmpty) {
      await HabitMilestone.db.insert(session, toInsert, ignoreConflicts: true);
    }
  }

  // ---------------------------------------------------------------------------
  // First-Run Demo Seeding (4 realistic habits, ~60 days of history)
  // ---------------------------------------------------------------------------

  Future<void> _seedIfEmpty(OfflineSyncDatabaseSession session) async {
    final existingCount = await Habit.db.count(session);
    if (existingCount > 0) return;

    final todayKey = CalendarDateKey.todayKey();
    final now = DateTime.now().toUtc();
    final rng = math.Random(2026);

    final demoHabits = <Habit>[
      Habit(
        id: _uuid.v5obj(userId.uuid, 'demo:deep_work_2h'),
        title: 'Deep Work (2h)',
        description: 'Uninterrupted engineering or architecture focus block',
        category: 'Engineering',
        colorHex: '#00FF66',
        scheduleType: HabitScheduleType.daily,
        targetPerPeriod: 1,
        freezeAllowancePerMonth: 2,
        sortOrder: 0,
        createdAt: now.subtract(const Duration(days: 65)),
        updatedAt: now,
      ),
      Habit(
        id: _uuid.v5obj(userId.uuid, 'demo:strength_training'),
        title: 'Strength Training',
        description: 'Progressive overload compound lifts (4 sessions/wk)',
        category: 'Health',
        colorHex: '#00D4FF',
        scheduleType: HabitScheduleType.weekly,
        targetPerPeriod: 4,
        freezeAllowancePerMonth: 2,
        sortOrder: 1,
        createdAt: now.subtract(const Duration(days: 65)),
        updatedAt: now,
      ),
      Habit(
        id: _uuid.v5obj(userId.uuid, 'demo:gate_ece_practice'),
        title: 'GATE ECE Practice',
        description: 'Timed signals, networks & analog problem set',
        category: 'Learning',
        colorHex: '#FFB020',
        scheduleType: HabitScheduleType.specificDays,
        targetPerPeriod: 1,
        targetWeekdays: '1,2,3,4,5',
        freezeAllowancePerMonth: 3,
        sortOrder: 2,
        createdAt: now.subtract(const Duration(days: 65)),
        updatedAt: now,
      ),
      Habit(
        id: _uuid.v5obj(userId.uuid, 'demo:evening_reading'),
        title: 'Evening Reading',
        description:
            '25 pages of technical or non-fiction reading before sleep',
        category: 'Mindfulness',
        colorHex: '#A855F7',
        scheduleType: HabitScheduleType.daily,
        targetPerPeriod: 1,
        freezeAllowancePerMonth: 2,
        sortOrder: 3,
        createdAt: now.subtract(const Duration(days: 65)),
        updatedAt: now,
      ),
    ];

    const notes = <String>[
      'Clean 2h block — finished CRDT merge flow.',
      'Hit a new PR on weighted pull-ups.',
      'Solved 18 PYQs on Laplace & control systems.',
      'Finished Designing Data-Intensive Applications ch. 7.',
      'Zero context switches, solid momentum.',
      'Short deload session, felt energized.',
    ];

    final checkIns = <HabitCheckIn>[];
    for (var hi = 0; hi < demoHabits.length; hi++) {
      final h = demoHabits[hi];
      final hId = h.id!;
      final target = CalendarDateKey.dailyTarget(h);

      for (var d = 60; d >= 0; d--) {
        final key = CalendarDateKey.addDays(todayKey, -d);
        if (!CalendarDateKey.isScheduledOnKey(h, key)) continue;

        // Leave one or two habits pending today so the check-in deck feels actionable.
        if (d == 0) {
          if (hi == 0 || hi == 3) {
            checkIns.add(
              HabitCheckIn(
                id: checkInIdFor(hId, key),
                habitId: hId,
                dateKey: key,
                completedCount: target,
                note: hi == 0
                    ? 'Morning architecture sprint wrapped.'
                    : 'Read 30 pages before wind-down.',
                loggedAt: now,
              ),
            );
          }
          continue;
        }

        // Add one recent streak freeze on Deep Work so cyan badge shines.
        if (hi == 0 && d == 6) {
          checkIns.add(
            HabitCheckIn(
              id: checkInIdFor(hId, key),
              habitId: hId,
              dateKey: key,
              completedCount: 0,
              isFrozen: true,
              note: 'Travel day — streak freeze applied.',
              loggedAt: CalendarDateKey.parse(key),
            ),
          );
          continue;
        }

        final isRecent = d <= (hi == 0 ? 18 : 11);
        final prob = switch (h.scheduleType) {
          HabitScheduleType.weekly => isRecent ? 0.65 : 0.58,
          HabitScheduleType.specificDays => isRecent ? 0.92 : 0.78,
          _ => isRecent ? 0.95 : 0.76,
        };

        if (rng.nextDouble() < prob) {
          checkIns.add(
            HabitCheckIn(
              id: checkInIdFor(hId, key),
              habitId: hId,
              dateKey: key,
              completedCount: target,
              note: d < 18 && d % 4 == hi % 4
                  ? notes[(hi + d) % notes.length]
                  : null,
              loggedAt: CalendarDateKey.parse(key).add(
                Duration(hours: 7 + rng.nextInt(14)),
              ),
            ),
          );
        }
      }
    }

    await Habit.db.insert(session, demoHabits, ignoreConflicts: true);
    if (checkIns.isNotEmpty) {
      await HabitCheckIn.db.insert(session, checkIns, ignoreConflicts: true);
    }

    // Seed initial milestone rows for any demo habits already crossing thresholds.
    for (final h in demoHabits) {
      await _syncMilestonesForHabit(session, h);
    }
  }

  String? _nullIfEmpty(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    unawaited(_disposeAsync());
    super.dispose();
  }

  Future<void> _disposeAsync() async {
    await _habitsSub?.cancel();
    await _checkInsSub?.cancel();
    await _milestonesSub?.cancel();
    await _cancelContinuousSync();
    final session = _session;
    _session = null;
    if (session != null) {
      await session.close();
    }
  }
}
