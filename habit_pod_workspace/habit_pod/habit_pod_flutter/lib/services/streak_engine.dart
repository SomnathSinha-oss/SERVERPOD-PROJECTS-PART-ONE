import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:habit_pod_client/habit_pod_client.dart';

/// Supported habit schedule modes matching `Habit.scheduleType`.
abstract final class HabitScheduleType {
  static const String daily = 'daily';
  static const String weekly = 'weekly';
  static const String specificDays = 'specific_days';
}

/// Canonical milestone identifiers matching `HabitMilestone.milestoneType`.
abstract final class HabitMilestoneType {
  static const String streak7 = 'streak_7';
  static const String streak30 = 'streak_30';
  static const String streak100 = 'streak_100';
  static const String total50 = 'total_50';

  static const List<String> ordered = <String>[
    streak7,
    streak30,
    streak100,
    total50,
  ];

  static String shortBadge(String type) => switch (type) {
    streak7 => '7d',
    streak30 => '30d',
    streak100 => '100d',
    total50 => '50x',
    _ => type,
  };

  static String label(String type) => switch (type) {
    streak7 => '7-Day Streak',
    streak30 => '30-Day Streak',
    streak100 => '100-Day Streak',
    total50 => '50 Check-Ins',
    _ => type,
  };
}

/// Discrete heatmap cell produced by [HabitStreakEngine] for a single calendar
/// day in the 52-week contribution matrix.
@immutable
class HeatmapCell {
  const HeatmapCell({
    required this.dateKey,
    required this.date,
    required this.completed,
    required this.target,
    required this.level,
    required this.isFrozen,
  });

  /// Normalized local calendar date key (`YYYY-MM-DD`).
  final String dateKey;

  /// Calendar date represented in UTC midnight (immune to DST shifts).
  final DateTime date;

  /// Completed units (or completed scheduled habits for aggregate view).
  final int completed;

  /// Target units (or scheduled habits for aggregate view).
  final int target;

  /// Discrete intensity level in `0..4` matching the 5-step heatmap scale.
  final int level;

  /// True when the day was preserved via a streak freeze.
  final bool isFrozen;

  double get ratio => target <= 0 ? 0 : (completed / target).clamp(0.0, 1.0);
}

/// Weekly consistency bar data point (ISO week Mon–Sun).
@immutable
class WeeklyConsistencyPoint {
  const WeeklyConsistencyPoint({
    required this.weekStart,
    required this.weekStartKey,
    required this.label,
    required this.completed,
    required this.target,
  });

  final DateTime weekStart;
  final String weekStartKey;
  final String label;
  final int completed;
  final int target;

  double get ratio => target <= 0 ? 0 : (completed / target).clamp(0.0, 1.0);
  int get percent => (ratio * 100).round();
}

/// Output snapshot returned by [HabitStreakEngine.computeStats].
@immutable
class StreakStats {
  const StreakStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.completionRate30d,
    required this.totalCheckIns,
    required this.freezesUsedThisMonth,
    required this.freezeAllowancePerMonth,
    required this.weeklyConsistency,
    required this.qualifiedMilestoneTypes,
    required this.unlockedMilestones,
    required this.recentCheckIns,
  });

  final int currentStreak;
  final int longestStreak;
  final double completionRate30d;
  final int totalCheckIns;
  final int freezesUsedThisMonth;
  final int freezeAllowancePerMonth;
  final List<WeeklyConsistencyPoint> weeklyConsistency;
  final Set<String> qualifiedMilestoneTypes;
  final List<HabitMilestone> unlockedMilestones;
  final List<HabitCheckIn> recentCheckIns;

  int get freezesRemaining =>
      math.max(0, freezeAllowancePerMonth - freezesUsedThisMonth);
}

/// Pure-Dart, DST-safe calendar date utilities operating strictly on
/// `YYYY-MM-DD` keys using UTC-midnight arithmetic.
abstract final class CalendarDateKey {
  static const List<String> shortMonths = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> shortWeekdays = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> initialWeekdays = <String>[
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  /// Returns today's normalized local calendar date key (`YYYY-MM-DD`).
  static String todayKey([DateTime? now]) {
    final local = now ?? DateTime.now();
    return format(local.year, local.month, local.day);
  }

  /// Normalizes any [DateTime] into a UTC-midnight date representing its
  /// local calendar `(year, month, day)`. Using UTC midnight guarantees
  /// adding/subtracting days never skips or duplicates a day across DST.
  static DateTime normalize(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  /// Formats explicit calendar components as `YYYY-MM-DD`.
  static String format(int year, int month, int day) {
    final y = year.toString().padLeft(4, '0');
    final m = month.toString().padLeft(2, '0');
    final d = day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Returns the `YYYY-MM-DD` key for [date]'s calendar components.
  static String fromDate(DateTime date) =>
      format(date.year, date.month, date.day);

  /// Parses a `YYYY-MM-DD` key into a UTC-midnight [DateTime].
  static DateTime parse(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return normalize(DateTime.now());
    final year = int.tryParse(parts[0]) ?? 2026;
    final month = int.tryParse(parts[1]) ?? 1;
    final day = int.tryParse(parts[2]) ?? 1;
    return DateTime.utc(year, month, day);
  }

  /// Shifts a `YYYY-MM-DD` key by [days] calendar days without DST drift.
  static String addDays(String key, int days) {
    final base = parse(key);
    final shifted = DateTime.utc(base.year, base.month, base.day + days);
    return format(shifted.year, shifted.month, shifted.day);
  }

  /// Exact calendar day difference `a - b` (positive when `a` is after `b`).
  static int diffDays(String aKey, String bKey) {
    return parse(aKey).difference(parse(bKey)).inDays;
  }

  /// Returns the Monday (`weekday == 1`) of [key]'s ISO week.
  static String startOfIsoWeek(String key) {
    final date = parse(key);
    return addDays(key, -(date.weekday - DateTime.monday));
  }

  /// Returns ISO weekday `1` (Mon) .. `7` (Sun) for [key].
  static int weekday(String key) => parse(key).weekday;

  static String formatTooltipDate(DateTime date) {
    final month = shortMonths[date.month - 1];
    return '$month ${date.day}, ${date.year}';
  }

  static String formatShortDate(DateTime date) {
    final month = shortMonths[date.month - 1];
    return '$month ${date.day}';
  }

  static Set<int> parseWeekdays(String? raw) {
    if (raw == null || raw.trim().isEmpty) return <int>{};
    return raw
        .split(',')
        .map((e) => int.tryParse(e.trim()))
        .whereType<int>()
        .where((d) => d >= 1 && d <= 7)
        .toSet();
  }

  static String scheduleBadge(Habit habit) {
    switch (habit.scheduleType) {
      case HabitScheduleType.weekly:
        return '${habit.targetPerPeriod}x/wk';
      case HabitScheduleType.specificDays:
        final days = parseWeekdays(habit.targetWeekdays).toList()..sort();
        if (days.isEmpty) return 'Custom';
        if (listEquals(days, const <int>[1, 2, 3, 4, 5])) return 'Mon–Fri';
        return days.map((d) => shortWeekdays[d - 1]).join('/');
      case HabitScheduleType.daily:
      default:
        return habit.targetPerPeriod > 1
            ? '${habit.targetPerPeriod}x/day'
            : 'Daily';
    }
  }

  static bool isScheduledOnKey(Habit habit, String dateKey) {
    switch (habit.scheduleType) {
      case HabitScheduleType.specificDays:
        final days = parseWeekdays(habit.targetWeekdays);
        return days.isEmpty || days.contains(weekday(dateKey));
      case HabitScheduleType.weekly:
      case HabitScheduleType.daily:
      default:
        return true;
    }
  }

  static bool isScheduledOn(Habit habit, DateTime date) =>
      isScheduledOnKey(habit, fromDate(date));

  static int dailyTarget(Habit habit) {
    if (habit.scheduleType == HabitScheduleType.weekly) return 1;
    return math.max(1, habit.targetPerPeriod);
  }
}

/// Pure-Dart flexible streak & 52-week heatmap engine.
abstract final class HabitStreakEngine {
  /// Maps a completion ratio (`0.0`..`1.0`) to a discrete heatmap level `0..4`.
  static int levelForRatio(double ratio, {int completed = 0}) {
    if (completed <= 0 || ratio <= 0) return 0;
    if (ratio < 0.25) return 1;
    if (ratio < 0.5) return 2;
    if (ratio < 1.0) return 3;
    return 4;
  }

  /// Evaluates streak metrics, 30-day completion rate, 8-week ISO consistency,
  /// monthly freeze usage, and milestone thresholds for [habit].
  static StreakStats computeStats({
    required Habit habit,
    required Map<String, HabitCheckIn> checkInsByDate,
    required List<HabitMilestone> persistedMilestones,
    String? todayKey,
    int longestLookbackDays = 365,
  }) {
    final anchorKey = todayKey ?? CalendarDateKey.todayKey();
    final anchorDate = CalendarDateKey.parse(anchorKey);
    final dailyTarget = CalendarDateKey.dailyTarget(habit);

    bool isComplete(String key) {
      final entry = checkInsByDate[key];
      return entry != null && entry.completedCount >= dailyTarget;
    }

    bool isFrozen(String key) => checkInsByDate[key]?.isFrozen ?? false;

    int currentStreak = 0;
    int longestStreak = 0;

    if (habit.scheduleType == HabitScheduleType.weekly) {
      final weeklyTarget = math.max(1, habit.targetPerPeriod);

      int weekScore(String weekStartKey) {
        var score = 0;
        for (var i = 0; i < 7; i++) {
          final k = CalendarDateKey.addDays(weekStartKey, i);
          if (isComplete(k) || isFrozen(k)) score++;
        }
        return score;
      }

      final currentWeekStart = CalendarDateKey.startOfIsoWeek(anchorKey);
      var cursorWeek = currentWeekStart;

      // Gracefully keep the streak alive while the current ISO week is still
      // in progress and hasn't met its quota yet.
      if (weekScore(cursorWeek) < weeklyTarget) {
        cursorWeek = CalendarDateKey.addDays(cursorWeek, -7);
      }

      while (currentStreak < 260) {
        if (weekScore(cursorWeek) >= weeklyTarget) {
          currentStreak++;
          cursorWeek = CalendarDateKey.addDays(cursorWeek, -7);
        } else {
          break;
        }
      }

      // Compute longest ISO-week streak across trailing 52 weeks (or earlier
      // history if check-ins exist).
      final totalWeeks = math.max(52, (longestLookbackDays / 7).ceil());
      var run = 0;
      for (var w = totalWeeks - 1; w >= 0; w--) {
        final ws = CalendarDateKey.addDays(currentWeekStart, -w * 7);
        if (weekScore(ws) >= weeklyTarget) {
          run++;
          if (run > longestStreak) longestStreak = run;
        } else {
          run = 0;
        }
      }
    } else {
      // Daily and specific-weekday habits.
      // If today isn't completed or frozen yet, step back one day so yesterday's
      // active streak isn't broken prematurely.
      var cursor = anchorKey;
      if (!isComplete(cursor) && !isFrozen(cursor)) {
        cursor = CalendarDateKey.addDays(cursor, -1);
      }

      var scanned = 0;
      while (scanned < 500) {
        scanned++;
        if (!CalendarDateKey.isScheduledOnKey(habit, cursor)) {
          cursor = CalendarDateKey.addDays(cursor, -1);
          continue;
        }
        if (isComplete(cursor)) {
          currentStreak++;
          cursor = CalendarDateKey.addDays(cursor, -1);
        } else if (isFrozen(cursor)) {
          // A freeze protects the streak without incrementing the count.
          cursor = CalendarDateKey.addDays(cursor, -1);
        } else {
          break;
        }
      }

      // Compute longest streak over trailing lookback window (expanding if
      // older check-ins exist).
      var lookback = longestLookbackDays;
      if (checkInsByDate.isNotEmpty) {
        final earliestKey = checkInsByDate.keys.reduce(
          (a, b) => a.compareTo(b) < 0 ? a : b,
        );
        final diff = CalendarDateKey.diffDays(anchorKey, earliestKey) + 1;
        if (diff > lookback) lookback = diff;
      }

      var run = 0;
      for (var i = lookback - 1; i >= 0; i--) {
        final k = CalendarDateKey.addDays(anchorKey, -i);
        if (!CalendarDateKey.isScheduledOnKey(habit, k)) continue;
        if (isComplete(k)) {
          run++;
          if (run > longestStreak) longestStreak = run;
        } else if (isFrozen(k)) {
          continue;
        } else {
          run = 0;
        }
      }
    }

    if (currentStreak > longestStreak) longestStreak = currentStreak;

    // 30-day completion rate.
    var due30 = 0;
    var done30 = 0;
    if (habit.scheduleType == HabitScheduleType.weekly) {
      due30 = math.max(1, ((30 / 7) * habit.targetPerPeriod).round());
      for (var i = 0; i < 30; i++) {
        final k = CalendarDateKey.addDays(anchorKey, -i);
        if (isComplete(k)) done30++;
      }
    } else {
      for (var i = 0; i < 30; i++) {
        final k = CalendarDateKey.addDays(anchorKey, -i);
        if (!CalendarDateKey.isScheduledOnKey(habit, k)) continue;
        if (isFrozen(k)) continue;
        due30++;
        if (isComplete(k)) done30++;
      }
    }
    final rate30 = due30 == 0 ? 0.0 : (done30 / due30).clamp(0.0, 1.0);

    // Total check-ins, monthly freeze usage, and recent history list.
    var totalCheckIns = 0;
    var freezesThisMonth = 0;
    final recent = <HabitCheckIn>[];
    for (final entry in checkInsByDate.values) {
      if (entry.completedCount >= dailyTarget) {
        totalCheckIns++;
      }
      final parsed = CalendarDateKey.parse(entry.dateKey);
      if (entry.isFrozen &&
          parsed.year == anchorDate.year &&
          parsed.month == anchorDate.month) {
        freezesThisMonth++;
      }
      if (entry.completedCount > 0 ||
          entry.isFrozen ||
          (entry.note != null && entry.note!.trim().isNotEmpty)) {
        recent.add(entry);
      }
    }
    recent.sort((a, b) => b.dateKey.compareTo(a.dateKey));

    // Last 8 ISO weeks consistency.
    final currentWeekStart = CalendarDateKey.startOfIsoWeek(anchorKey);
    final weeklyConsistency = <WeeklyConsistencyPoint>[];
    for (var w = 7; w >= 0; w--) {
      final wsKey = CalendarDateKey.addDays(currentWeekStart, -w * 7);
      final wsDate = CalendarDateKey.parse(wsKey);
      var completed = 0;
      var target = 0;

      if (habit.scheduleType == HabitScheduleType.weekly) {
        target = math.max(1, habit.targetPerPeriod);
        for (var i = 0; i < 7; i++) {
          final k = CalendarDateKey.addDays(wsKey, i);
          if (k.compareTo(anchorKey) > 0) break;
          if (isComplete(k)) completed++;
        }
      } else {
        for (var i = 0; i < 7; i++) {
          final k = CalendarDateKey.addDays(wsKey, i);
          if (!CalendarDateKey.isScheduledOnKey(habit, k)) continue;
          target++;
          if (isComplete(k) || isFrozen(k)) completed++;
        }
      }

      weeklyConsistency.add(
        WeeklyConsistencyPoint(
          weekStart: wsDate,
          weekStartKey: wsKey,
          label: CalendarDateKey.formatShortDate(wsDate),
          completed: completed,
          target: math.max(1, target),
        ),
      );
    }

    // Evaluate milestone thresholds.
    final isWeekly = habit.scheduleType == HabitScheduleType.weekly;
    final bestStreak = math.max(currentStreak, longestStreak);
    final qualified = <String>{
      if (bestStreak >= (isWeekly ? 4 : 7)) HabitMilestoneType.streak7,
      if (bestStreak >= (isWeekly ? 12 : 30)) HabitMilestoneType.streak30,
      if (bestStreak >= (isWeekly ? 26 : 100)) HabitMilestoneType.streak100,
      if (totalCheckIns >= 50) HabitMilestoneType.total50,
    };

    final byType = <String, HabitMilestone>{
      for (final m in persistedMilestones) m.milestoneType: m,
    };
    if (habit.id != null) {
      for (final type in qualified) {
        byType.putIfAbsent(
          type,
          () => HabitMilestone(
            habitId: habit.id!,
            milestoneType: type,
            achievedAt: anchorDate,
          ),
        );
      }
    }

    final unlocked = byType.values.toList()
      ..sort(
        (a, b) => HabitMilestoneType.ordered
            .indexOf(a.milestoneType)
            .compareTo(HabitMilestoneType.ordered.indexOf(b.milestoneType)),
      );

    return StreakStats(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      completionRate30d: rate30,
      totalCheckIns: totalCheckIns,
      freezesUsedThisMonth: freezesThisMonth,
      freezeAllowancePerMonth: habit.freezeAllowancePerMonth,
      weeklyConsistency: weeklyConsistency,
      qualifiedMilestoneTypes: qualified,
      unlockedMilestones: unlocked,
      recentCheckIns: recent.take(12).toList(),
    );
  }

  /// Generates a 52-week contribution heatmap matrix ending on [todayKey].
  static List<HeatmapCell> buildHeatmap52Weeks({
    required Iterable<Habit> habits,
    required Map<UuidValue, Map<String, HabitCheckIn>> checkInsByHabit,
    Habit? isolatedHabit,
    String? todayKey,
  }) {
    final anchorKey = todayKey ?? CalendarDateKey.todayKey();
    final endWeekStart = CalendarDateKey.startOfIsoWeek(anchorKey);
    final startKey = CalendarDateKey.addDays(endWeekStart, -51 * 7);
    final totalDays = CalendarDateKey.diffDays(anchorKey, startKey) + 1;
    final activeHabits = habits.where((h) => !h.isArchived).toList();

    final cells = <HeatmapCell>[];
    for (var i = 0; i < totalDays; i++) {
      final key = CalendarDateKey.addDays(startKey, i);
      final date = CalendarDateKey.parse(key);

      if (isolatedHabit != null && isolatedHabit.id != null) {
        final entry = checkInsByHabit[isolatedHabit.id!]?[key];
        final isScheduled = CalendarDateKey.isScheduledOnKey(
          isolatedHabit,
          key,
        );
        final target = isScheduled
            ? CalendarDateKey.dailyTarget(isolatedHabit)
            : 0;
        final completed = entry?.completedCount ?? 0;
        final isFrozen = entry?.isFrozen ?? false;
        final ratio = target <= 0 ? 0.0 : (completed / target).clamp(0.0, 1.0);
        cells.add(
          HeatmapCell(
            dateKey: key,
            date: date,
            completed: completed,
            target: target,
            level: isFrozen ? 0 : levelForRatio(ratio, completed: completed),
            isFrozen: isFrozen,
          ),
        );
      } else {
        var target = 0;
        var completed = 0;
        var frozen = 0;
        for (final h in activeHabits) {
          if (h.id == null) continue;
          if (!CalendarDateKey.isScheduledOnKey(h, key)) continue;
          target++;
          final entry = checkInsByHabit[h.id!]?[key];
          if (entry == null) continue;
          if (entry.completedCount >= CalendarDateKey.dailyTarget(h)) {
            completed++;
          } else if (entry.isFrozen) {
            frozen++;
          }
        }
        final ratio = target <= 0 ? 0.0 : (completed / target).clamp(0.0, 1.0);
        final isFrozen = target > 0 && completed == 0 && frozen > 0;
        cells.add(
          HeatmapCell(
            dateKey: key,
            date: date,
            completed: completed,
            target: target,
            level: isFrozen ? 0 : levelForRatio(ratio, completed: completed),
            isFrozen: isFrozen,
          ),
        );
      }
    }

    return cells;
  }
}
