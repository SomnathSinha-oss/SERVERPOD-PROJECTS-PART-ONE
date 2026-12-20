import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:habit_pod_client/habit_pod_client.dart';

import '../services/habit_sync_service.dart';
import '../services/streak_engine.dart';

export '../services/habit_sync_service.dart' show HabitFormData, SyncStatus;
export '../services/streak_engine.dart'
    show
        CalendarDateKey,
        HabitMilestoneType,
        HabitScheduleType,
        HabitStreakEngine,
        HeatmapCell,
        StreakStats,
        WeeklyConsistencyPoint;

/// Backward-compatible type aliases for UI widgets.
typedef HabitAnalytics = StreakStats;
typedef HeatmapDaySummary = HeatmapCell;
typedef HabitDates = CalendarDateKey;

/// Filter options rendered as chips in the Left Sidebar.
abstract final class HabitCategories {
  static const String all = 'All';
  static const String health = 'Health';
  static const String engineering = 'Engineering';
  static const String learning = 'Learning';
  static const String mindfulness = 'Mindfulness';
  static const String archived = 'Archived';

  static const List<String> filters = <String>[
    all,
    health,
    engineering,
    learning,
    mindfulness,
    archived,
  ];

  static const List<String> editable = <String>[
    health,
    engineering,
    learning,
    mindfulness,
  ];
}

/// Controller contract consumed by `HabitShell` and its panes.
abstract class HabitController extends ChangeNotifier {
  SyncStatus get syncStatus;
  String? get syncError => null;
  DateTime get today;
  String get todayKey;
  String get searchQuery;
  String get selectedCategory;
  UuidValue? get selectedHabitId;
  bool get isolateHeatmapToSelected;
  bool get isReady => true;

  List<Habit> get allHabits;
  List<Habit> get filteredHabits;
  List<Habit> get todayHabits;
  Habit? get selectedHabit;

  int get completedTodayCount;
  int get scheduledTodayCount;
  int get bestActiveStreak;

  HabitCheckIn? checkInFor(UuidValue habitId, DateTime date);
  HabitCheckIn? checkInForKey(UuidValue habitId, String dateKey);
  Iterable<HabitCheckIn> allCheckInsFor(UuidValue habitId);
  HabitAnalytics analyticsFor(Habit habit);
  List<HeatmapDaySummary> buildHeatmapDays({required bool isolateToSelected});

  void setSearchQuery(String query);
  void setCategory(String category);
  void selectHabit(UuidValue? habitId);
  void setIsolateHeatmap(bool isolate);

  Future<void> triggerSync();
  Future<void> createHabit(HabitFormData data);
  Future<void> updateHabit(UuidValue habitId, HabitFormData data);
  Future<void> toggleArchiveHabit(UuidValue habitId);
  Future<void> deleteHabit(UuidValue habitId);

  Future<void> toggleCheckIn(UuidValue habitId, DateTime date);
  Future<void> incrementCheckIn(UuidValue habitId, DateTime date);
  Future<void> decrementCheckIn(UuidValue habitId, DateTime date);
  Future<void> toggleFreeze(UuidValue habitId, DateTime date);
  Future<void> updateNote(UuidValue habitId, DateTime date, String note);
}

/// Production local-first controller backed by [HabitSyncService] (Serverpod
/// 4.2 SQLite CRDT engine + continuous sync state machine).
class SyncedHabitController extends HabitController {
  SyncedHabitController({
    required this.syncService,
    DateTime? now,
  }) : _todayKey = CalendarDateKey.todayKey(now),
       _today = CalendarDateKey.parse(CalendarDateKey.todayKey(now)) {
    syncService.addListener(_handleServiceChanged);
    unawaited(syncService.initialize());
  }

  final HabitSyncService syncService;
  final String _todayKey;
  final DateTime _today;

  String _searchQuery = '';
  String _selectedCategory = HabitCategories.all;
  UuidValue? _selectedHabitId;
  bool _isolateHeatmapToSelected = false;

  final Map<UuidValue, StreakStats> _analyticsCache =
      <UuidValue, StreakStats>{};

  void _handleServiceChanged() {
    _analyticsCache.clear();
    final habits = syncService.snapshot.habits;
    if (_selectedHabitId == null && habits.isNotEmpty) {
      _selectedHabitId = habits.first.id;
    } else if (_selectedHabitId != null &&
        !habits.any((h) => h.id == _selectedHabitId)) {
      _selectedHabitId = habits.isNotEmpty ? habits.first.id : null;
    }
    notifyListeners();
  }

  @override
  bool get isReady => syncService.isReady;

  @override
  SyncStatus get syncStatus => syncService.syncStatus;

  @override
  String? get syncError => syncService.syncError;

  @override
  DateTime get today => _today;

  @override
  String get todayKey => _todayKey;

  @override
  String get searchQuery => _searchQuery;

  @override
  String get selectedCategory => _selectedCategory;

  @override
  UuidValue? get selectedHabitId => _selectedHabitId;

  @override
  bool get isolateHeatmapToSelected => _isolateHeatmapToSelected;

  @override
  List<Habit> get allHabits => syncService.snapshot.habits;

  @override
  List<Habit> get filteredHabits {
    final q = _searchQuery.trim().toLowerCase();
    final isArchivedFilter = _selectedCategory == HabitCategories.archived;
    return allHabits.where((h) {
      if (isArchivedFilter) {
        if (!h.isArchived) return false;
      } else {
        if (h.isArchived) return false;
        if (_selectedCategory != HabitCategories.all &&
            h.category != _selectedCategory) {
          return false;
        }
      }
      if (q.isEmpty) return true;
      return h.title.toLowerCase().contains(q) ||
          (h.description?.toLowerCase().contains(q) ?? false) ||
          h.category.toLowerCase().contains(q);
    }).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  @override
  List<Habit> get todayHabits =>
      allHabits
          .where(
            (h) =>
                !h.isArchived && CalendarDateKey.isScheduledOnKey(h, _todayKey),
          )
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  @override
  Habit? get selectedHabit {
    final id = _selectedHabitId;
    if (id != null) {
      for (final h in allHabits) {
        if (h.id == id) return h;
      }
    }
    return filteredHabits.isNotEmpty
        ? filteredHabits.first
        : (allHabits.isNotEmpty ? allHabits.first : null);
  }

  @override
  int get completedTodayCount {
    var count = 0;
    for (final h in todayHabits) {
      final entry = checkInForKey(h.id!, _todayKey);
      if (entry != null &&
          entry.completedCount >= CalendarDateKey.dailyTarget(h)) {
        count++;
      }
    }
    return count;
  }

  @override
  int get scheduledTodayCount => todayHabits.length;

  @override
  int get bestActiveStreak {
    var best = 0;
    for (final h in allHabits.where((h) => !h.isArchived)) {
      final streak = analyticsFor(h).currentStreak;
      if (streak > best) best = streak;
    }
    return best;
  }

  @override
  HabitCheckIn? checkInFor(UuidValue habitId, DateTime date) =>
      checkInForKey(habitId, CalendarDateKey.fromDate(date));

  @override
  HabitCheckIn? checkInForKey(UuidValue habitId, String dateKey) =>
      syncService.snapshot.checkInsByHabit[habitId]?[dateKey];

  @override
  Iterable<HabitCheckIn> allCheckInsFor(UuidValue habitId) =>
      syncService.snapshot.checkInsByHabit[habitId]?.values ??
      const <HabitCheckIn>[];

  @override
  HabitAnalytics analyticsFor(Habit habit) {
    final id = habit.id!;
    return _analyticsCache.putIfAbsent(
      id,
      () => HabitStreakEngine.computeStats(
        habit: habit,
        checkInsByDate:
            syncService.snapshot.checkInsByHabit[id] ??
            const <String, HabitCheckIn>{},
        persistedMilestones:
            syncService.snapshot.milestonesByHabit[id] ??
            const <HabitMilestone>[],
        todayKey: _todayKey,
      ),
    );
  }

  @override
  List<HeatmapDaySummary> buildHeatmapDays({required bool isolateToSelected}) {
    return HabitStreakEngine.buildHeatmap52Weeks(
      habits: allHabits,
      checkInsByHabit: syncService.snapshot.checkInsByHabit,
      isolatedHabit: isolateToSelected ? selectedHabit : null,
      todayKey: _todayKey,
    );
  }

  @override
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  @override
  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  @override
  void selectHabit(UuidValue? habitId) {
    if (_selectedHabitId == habitId) return;
    _selectedHabitId = habitId;
    notifyListeners();
  }

  @override
  void setIsolateHeatmap(bool isolate) {
    if (_isolateHeatmapToSelected == isolate) return;
    _isolateHeatmapToSelected = isolate;
    notifyListeners();
  }

  @override
  Future<void> triggerSync() => syncService.startSync(manual: true);

  @override
  Future<void> createHabit(HabitFormData data) async {
    final created = await syncService.createHabit(data);
    _selectedHabitId = created.id;
    notifyListeners();
  }

  @override
  Future<void> updateHabit(UuidValue habitId, HabitFormData data) =>
      syncService.updateHabit(habitId, data);

  @override
  Future<void> toggleArchiveHabit(UuidValue habitId) =>
      syncService.toggleArchiveHabit(habitId);

  @override
  Future<void> deleteHabit(UuidValue habitId) =>
      syncService.deleteHabit(habitId);

  @override
  Future<void> toggleCheckIn(UuidValue habitId, DateTime date) =>
      syncService.toggleCheckIn(habitId, CalendarDateKey.fromDate(date));

  @override
  Future<void> incrementCheckIn(UuidValue habitId, DateTime date) =>
      syncService.incrementCheckIn(habitId, CalendarDateKey.fromDate(date));

  @override
  Future<void> decrementCheckIn(UuidValue habitId, DateTime date) =>
      syncService.decrementCheckIn(habitId, CalendarDateKey.fromDate(date));

  @override
  Future<void> toggleFreeze(UuidValue habitId, DateTime date) =>
      syncService.toggleFreeze(habitId, CalendarDateKey.fromDate(date));

  @override
  Future<void> updateNote(UuidValue habitId, DateTime date, String note) =>
      syncService.updateNote(habitId, CalendarDateKey.fromDate(date), note);

  @override
  void dispose() {
    syncService.removeListener(_handleServiceChanged);
    syncService.dispose();
    super.dispose();
  }
}

/// Deterministic in-memory fallback controller useful for widget tests and
/// offline UI previews without opening SQLite.
class InMemoryHabitController extends HabitController {
  InMemoryHabitController({DateTime? now})
    : _todayKey = CalendarDateKey.todayKey(now),
      _today = CalendarDateKey.parse(CalendarDateKey.todayKey(now)) {
    _seed();
  }

  final String _todayKey;
  final DateTime _today;
  SyncStatus _syncStatus = SyncStatus.offline;
  String _searchQuery = '';
  String _selectedCategory = HabitCategories.all;
  UuidValue? _selectedHabitId;
  bool _isolateHeatmapToSelected = false;

  final List<Habit> _habits = <Habit>[];
  final Map<UuidValue, Map<String, HabitCheckIn>> _checkIns =
      <UuidValue, Map<String, HabitCheckIn>>{};
  final Map<UuidValue, List<HabitMilestone>> _milestones =
      <UuidValue, List<HabitMilestone>>{};
  final Map<UuidValue, StreakStats> _analyticsCache =
      <UuidValue, StreakStats>{};

  static const _uuid = Uuid();

  @override
  SyncStatus get syncStatus => _syncStatus;

  @override
  DateTime get today => _today;

  @override
  String get todayKey => _todayKey;

  @override
  String get searchQuery => _searchQuery;

  @override
  String get selectedCategory => _selectedCategory;

  @override
  UuidValue? get selectedHabitId => _selectedHabitId;

  @override
  bool get isolateHeatmapToSelected => _isolateHeatmapToSelected;

  @override
  List<Habit> get allHabits => List<Habit>.unmodifiable(_habits);

  @override
  List<Habit> get filteredHabits {
    final q = _searchQuery.trim().toLowerCase();
    final isArchivedFilter = _selectedCategory == HabitCategories.archived;
    return _habits.where((h) {
      if (isArchivedFilter) {
        if (!h.isArchived) return false;
      } else {
        if (h.isArchived) return false;
        if (_selectedCategory != HabitCategories.all &&
            h.category != _selectedCategory) {
          return false;
        }
      }
      if (q.isEmpty) return true;
      return h.title.toLowerCase().contains(q) ||
          (h.description?.toLowerCase().contains(q) ?? false) ||
          h.category.toLowerCase().contains(q);
    }).toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  @override
  List<Habit> get todayHabits =>
      _habits
          .where(
            (h) =>
                !h.isArchived && CalendarDateKey.isScheduledOnKey(h, _todayKey),
          )
          .toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  @override
  Habit? get selectedHabit {
    final id = _selectedHabitId;
    if (id != null) {
      for (final h in _habits) {
        if (h.id == id) return h;
      }
    }
    return filteredHabits.isNotEmpty
        ? filteredHabits.first
        : (_habits.isNotEmpty ? _habits.first : null);
  }

  @override
  int get completedTodayCount {
    var count = 0;
    for (final h in todayHabits) {
      final entry = checkInForKey(h.id!, _todayKey);
      if (entry != null &&
          entry.completedCount >= CalendarDateKey.dailyTarget(h)) {
        count++;
      }
    }
    return count;
  }

  @override
  int get scheduledTodayCount => todayHabits.length;

  @override
  int get bestActiveStreak {
    var best = 0;
    for (final h in _habits.where((h) => !h.isArchived)) {
      final streak = analyticsFor(h).currentStreak;
      if (streak > best) best = streak;
    }
    return best;
  }

  @override
  HabitCheckIn? checkInFor(UuidValue habitId, DateTime date) =>
      checkInForKey(habitId, CalendarDateKey.fromDate(date));

  @override
  HabitCheckIn? checkInForKey(UuidValue habitId, String dateKey) =>
      _checkIns[habitId]?[dateKey];

  @override
  Iterable<HabitCheckIn> allCheckInsFor(UuidValue habitId) =>
      _checkIns[habitId]?.values ?? const <HabitCheckIn>[];

  @override
  HabitAnalytics analyticsFor(Habit habit) {
    final id = habit.id!;
    return _analyticsCache.putIfAbsent(
      id,
      () => HabitStreakEngine.computeStats(
        habit: habit,
        checkInsByDate: _checkIns[id] ?? const <String, HabitCheckIn>{},
        persistedMilestones: _milestones[id] ?? const <HabitMilestone>[],
        todayKey: _todayKey,
      ),
    );
  }

  @override
  List<HeatmapDaySummary> buildHeatmapDays({required bool isolateToSelected}) {
    return HabitStreakEngine.buildHeatmap52Weeks(
      habits: _habits,
      checkInsByHabit: _checkIns,
      isolatedHabit: isolateToSelected ? selectedHabit : null,
      todayKey: _todayKey,
    );
  }

  @override
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  @override
  void setCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  @override
  void selectHabit(UuidValue? habitId) {
    if (_selectedHabitId == habitId) return;
    _selectedHabitId = habitId;
    notifyListeners();
  }

  @override
  void setIsolateHeatmap(bool isolate) {
    if (_isolateHeatmapToSelected == isolate) return;
    _isolateHeatmapToSelected = isolate;
    notifyListeners();
  }

  @override
  Future<void> triggerSync() async {
    _syncStatus = SyncStatus.syncing;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _syncStatus = SyncStatus.offline;
    notifyListeners();
  }

  @override
  Future<void> createHabit(HabitFormData data) async {
    final id = _uuid.v7obj();
    final now = DateTime.now().toUtc();
    _habits.add(
      Habit(
        id: id,
        title: data.title.trim(),
        description: data.description?.trim().isEmpty == true
            ? null
            : data.description?.trim(),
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
      ),
    );
    _checkIns[id] = <String, HabitCheckIn>{};
    _milestones[id] = <HabitMilestone>[];
    _selectedHabitId = id;
    _analyticsCache.remove(id);
    notifyListeners();
  }

  @override
  Future<void> updateHabit(UuidValue habitId, HabitFormData data) async {
    final idx = _habits.indexWhere((h) => h.id == habitId);
    if (idx == -1) return;
    _habits[idx] = _habits[idx].copyWith(
      title: data.title.trim(),
      description: data.description?.trim().isEmpty == true
          ? null
          : data.description?.trim(),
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
    _analyticsCache.remove(habitId);
    notifyListeners();
  }

  @override
  Future<void> toggleArchiveHabit(UuidValue habitId) async {
    final idx = _habits.indexWhere((h) => h.id == habitId);
    if (idx == -1) return;
    _habits[idx] = _habits[idx].copyWith(
      isArchived: !_habits[idx].isArchived,
      updatedAt: DateTime.now().toUtc(),
    );
    _analyticsCache.remove(habitId);
    notifyListeners();
  }

  @override
  Future<void> deleteHabit(UuidValue habitId) async {
    _habits.removeWhere((h) => h.id == habitId);
    _checkIns.remove(habitId);
    _milestones.remove(habitId);
    _analyticsCache.remove(habitId);
    if (_selectedHabitId == habitId) {
      _selectedHabitId = _habits.isNotEmpty ? _habits.first.id : null;
    }
    notifyListeners();
  }

  @override
  Future<void> toggleCheckIn(UuidValue habitId, DateTime date) async {
    final key = CalendarDateKey.fromDate(date);
    if (key.compareTo(_todayKey) > 0) return;
    final habit = _habits.where((h) => h.id == habitId).firstOrNull;
    if (habit == null) return;
    final map = _checkIns.putIfAbsent(habitId, () => <String, HabitCheckIn>{});
    final target = CalendarDateKey.dailyTarget(habit);
    final existing = map[key];
    map[key] = existing == null
        ? HabitCheckIn(
            id: HabitSyncService.checkInIdFor(habitId, key),
            habitId: habitId,
            dateKey: key,
            completedCount: target,
            isFrozen: false,
            loggedAt: DateTime.now().toUtc(),
          )
        : existing.copyWith(
            completedCount: existing.completedCount >= target ? 0 : target,
            isFrozen: false,
            loggedAt: DateTime.now().toUtc(),
          );
    _analyticsCache.remove(habitId);
    notifyListeners();
  }

  @override
  Future<void> incrementCheckIn(UuidValue habitId, DateTime date) async {
    final key = CalendarDateKey.fromDate(date);
    if (key.compareTo(_todayKey) > 0) return;
    final habit = _habits.where((h) => h.id == habitId).firstOrNull;
    if (habit == null) return;
    final map = _checkIns.putIfAbsent(habitId, () => <String, HabitCheckIn>{});
    final maxCap = math.max(10, CalendarDateKey.dailyTarget(habit) * 2);
    final existing = map[key];
    map[key] = existing == null
        ? HabitCheckIn(
            id: HabitSyncService.checkInIdFor(habitId, key),
            habitId: habitId,
            dateKey: key,
            completedCount: 1,
            isFrozen: false,
            loggedAt: DateTime.now().toUtc(),
          )
        : existing.copyWith(
            completedCount: math.min(maxCap, existing.completedCount + 1),
            isFrozen: false,
            loggedAt: DateTime.now().toUtc(),
          );
    _analyticsCache.remove(habitId);
    notifyListeners();
  }

  @override
  Future<void> decrementCheckIn(UuidValue habitId, DateTime date) async {
    final key = CalendarDateKey.fromDate(date);
    final existing = _checkIns[habitId]?[key];
    if (existing == null || existing.completedCount <= 0) return;
    _checkIns[habitId]![key] = existing.copyWith(
      completedCount: existing.completedCount - 1,
      loggedAt: DateTime.now().toUtc(),
    );
    _analyticsCache.remove(habitId);
    notifyListeners();
  }

  @override
  Future<void> toggleFreeze(UuidValue habitId, DateTime date) async {
    final key = CalendarDateKey.fromDate(date);
    if (key.compareTo(_todayKey) > 0) return;
    final habit = _habits.where((h) => h.id == habitId).firstOrNull;
    if (habit == null) return;
    final map = _checkIns.putIfAbsent(habitId, () => <String, HabitCheckIn>{});
    final existing = map[key];
    if (existing != null && existing.isFrozen) {
      map[key] = existing.copyWith(
        isFrozen: false,
        loggedAt: DateTime.now().toUtc(),
      );
    } else if (analyticsFor(habit).freezesRemaining > 0) {
      map[key] = existing == null
          ? HabitCheckIn(
              id: HabitSyncService.checkInIdFor(habitId, key),
              habitId: habitId,
              dateKey: key,
              completedCount: 0,
              isFrozen: true,
              loggedAt: DateTime.now().toUtc(),
            )
          : existing.copyWith(
              completedCount: 0,
              isFrozen: true,
              loggedAt: DateTime.now().toUtc(),
            );
    }
    _analyticsCache.remove(habitId);
    notifyListeners();
  }

  @override
  Future<void> updateNote(UuidValue habitId, DateTime date, String note) async {
    final key = CalendarDateKey.fromDate(date);
    final map = _checkIns.putIfAbsent(habitId, () => <String, HabitCheckIn>{});
    final trimmed = note.trim();
    final existing = map[key];
    if (existing == null) {
      if (trimmed.isEmpty) return;
      map[key] = HabitCheckIn(
        id: HabitSyncService.checkInIdFor(habitId, key),
        habitId: habitId,
        dateKey: key,
        completedCount: 0,
        note: trimmed,
        loggedAt: DateTime.now().toUtc(),
      );
    } else {
      map[key] = existing.copyWith(
        note: trimmed.isEmpty ? null : trimmed,
        loggedAt: DateTime.now().toUtc(),
      );
    }
    _analyticsCache.remove(habitId);
    notifyListeners();
  }

  void _seed() {
    final rng = math.Random(2026);
    final habits = <Habit>[
      Habit(
        id: _uuid.v7obj(),
        title: 'Deep Work (2h)',
        category: HabitCategories.engineering,
        colorHex: '#00FF66',
        scheduleType: HabitScheduleType.daily,
        targetPerPeriod: 1,
        sortOrder: 0,
      ),
      Habit(
        id: _uuid.v7obj(),
        title: 'Strength Training',
        category: HabitCategories.health,
        colorHex: '#00D4FF',
        scheduleType: HabitScheduleType.weekly,
        targetPerPeriod: 4,
        sortOrder: 1,
      ),
      Habit(
        id: _uuid.v7obj(),
        title: 'GATE ECE Practice',
        category: HabitCategories.learning,
        colorHex: '#FFB020',
        scheduleType: HabitScheduleType.specificDays,
        targetPerPeriod: 1,
        targetWeekdays: '1,2,3,4,5',
        sortOrder: 2,
      ),
      Habit(
        id: _uuid.v7obj(),
        title: 'Evening Reading',
        category: HabitCategories.mindfulness,
        colorHex: '#A855F7',
        scheduleType: HabitScheduleType.daily,
        targetPerPeriod: 1,
        sortOrder: 3,
      ),
    ];

    for (var hi = 0; hi < habits.length; hi++) {
      final h = habits[hi];
      _habits.add(h);
      final map = <String, HabitCheckIn>{};
      _checkIns[h.id!] = map;
      _milestones[h.id!] = <HabitMilestone>[];
      for (var d = 60; d >= 0; d--) {
        final key = CalendarDateKey.addDays(_todayKey, -d);
        if (!CalendarDateKey.isScheduledOnKey(h, key)) continue;
        if (d == 0 && hi != 0) continue;
        if (rng.nextDouble() < 0.78) {
          map[key] = HabitCheckIn(
            id: HabitSyncService.checkInIdFor(h.id!, key),
            habitId: h.id!,
            dateKey: key,
            completedCount: 1,
            loggedAt: CalendarDateKey.parse(key),
          );
        }
      }
    }
    _selectedHabitId = _habits.first.id;
  }
}
