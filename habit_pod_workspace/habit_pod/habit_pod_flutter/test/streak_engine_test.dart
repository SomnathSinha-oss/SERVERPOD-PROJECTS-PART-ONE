import 'package:flutter_test/flutter_test.dart';
import 'package:habit_pod/controllers/habit_controller.dart';
import 'package:habit_pod/services/csv_export_service.dart';
import 'package:habit_pod_client/habit_pod_client.dart';

void main() {
  const uuid = Uuid();

  HabitCheckIn log(
    UuidValue habitId,
    String dateKey, {
    int count = 1,
    bool frozen = false,
    String? note,
  }) {
    return HabitCheckIn(
      id: uuid.v7obj(),
      habitId: habitId,
      dateKey: dateKey,
      completedCount: count,
      isFrozen: frozen,
      note: note,
      loggedAt: CalendarDateKey.parse(dateKey),
    );
  }

  group('CalendarDateKey', () {
    test('addDays crosses DST boundaries without drifting', () {
      // Spring-forward (2026-03-08) and fall-back (2026-11-01)
      expect(CalendarDateKey.addDays('2026-03-07', 1), '2026-03-08');
      expect(CalendarDateKey.addDays('2026-03-07', 2), '2026-03-09');
      expect(CalendarDateKey.addDays('2026-10-31', 2), '2026-11-02');
      expect(CalendarDateKey.diffDays('2026-11-02', '2026-10-31'), 2);
    });

    test('startOfIsoWeek always returns Monday', () {
      // 2026-12-19 is Saturday, 2026-12-20 is Sunday
      expect(CalendarDateKey.startOfIsoWeek('2026-12-19'), '2026-12-14');
      expect(CalendarDateKey.startOfIsoWeek('2026-12-20'), '2026-12-14');
      expect(CalendarDateKey.startOfIsoWeek('2026-12-14'), '2026-12-14');
    });

    test('scheduleBadge formats daily, weekly, and weekday schedules', () {
      final daily = Habit(
        title: 'A',
        category: 'Health',
        scheduleType: HabitScheduleType.daily,
        targetPerPeriod: 1,
      );
      final multiDaily = Habit(
        title: 'B',
        category: 'Health',
        scheduleType: HabitScheduleType.daily,
        targetPerPeriod: 3,
      );
      final weekly = Habit(
        title: 'C',
        category: 'Health',
        scheduleType: HabitScheduleType.weekly,
        targetPerPeriod: 4,
      );
      final monFri = Habit(
        title: 'D',
        category: 'Learning',
        scheduleType: HabitScheduleType.specificDays,
        targetWeekdays: '1,2,3,4,5',
      );
      final mwf = Habit(
        title: 'E',
        category: 'Learning',
        scheduleType: HabitScheduleType.specificDays,
        targetWeekdays: '1,3,5',
      );
      expect(CalendarDateKey.scheduleBadge(daily), 'Daily');
      expect(CalendarDateKey.scheduleBadge(multiDaily), '3x/day');
      expect(CalendarDateKey.scheduleBadge(weekly), '4x/wk');
      expect(CalendarDateKey.scheduleBadge(monFri), 'Mon–Fri');
      expect(CalendarDateKey.scheduleBadge(mwf), 'Mon/Wed/Fri');
    });
  });

  group('HabitStreakEngine', () {
    test(
      'daily habit preserves streak when today is pending and bridges freeze',
      () {
        final id = uuid.v7obj();
        final habit = Habit(
          id: id,
          title: 'Deep Work',
          category: 'Engineering',
          scheduleType: HabitScheduleType.daily,
          targetPerPeriod: 1,
        );
        final map = <String, HabitCheckIn>{
          '2026-12-18': log(id, '2026-12-18'),
          '2026-12-17': log(id, '2026-12-17', count: 0, frozen: true),
          '2026-12-16': log(id, '2026-12-16'),
          '2026-12-15': log(id, '2026-12-15'),
        };

        final stats = HabitStreakEngine.computeStats(
          habit: habit,
          checkInsByDate: map,
          persistedMilestones: const <HabitMilestone>[],
          todayKey: '2026-12-19',
        );

        expect(stats.currentStreak, 3);
        expect(stats.longestStreak, 3);
        expect(stats.freezesUsedThisMonth, 1);
        expect(stats.totalCheckIns, 3);
      },
    );

    test(
      'daily habit resets currentStreak on missed day while keeping longestStreak',
      () {
        final id = uuid.v7obj();
        final habit = Habit(
          id: id,
          title: 'Hydrate',
          category: 'Health',
          scheduleType: HabitScheduleType.daily,
          targetPerPeriod: 1,
        );
        // 4-day streak earlier, missed Dec 17 & Dec 18 -> current streak is 0
        final map = <String, HabitCheckIn>{
          '2026-12-10': log(id, '2026-12-10'),
          '2026-12-11': log(id, '2026-12-11'),
          '2026-12-12': log(id, '2026-12-12'),
          '2026-12-13': log(id, '2026-12-13'),
        };

        final stats = HabitStreakEngine.computeStats(
          habit: habit,
          checkInsByDate: map,
          persistedMilestones: const <HabitMilestone>[],
          todayKey: '2026-12-19',
        );

        expect(stats.currentStreak, 0);
        expect(stats.longestStreak, 4);
        expect(stats.totalCheckIns, 4);
      },
    );

    test('daily habit unlocks 7-day milestone once threshold is reached', () {
      final id = uuid.v7obj();
      final habit = Habit(
        id: id,
        title: 'Read',
        category: 'Mindfulness',
        scheduleType: HabitScheduleType.daily,
        targetPerPeriod: 1,
      );
      final map = <String, HabitCheckIn>{
        for (var i = 0; i < 7; i++)
          CalendarDateKey.addDays('2026-12-19', -i): log(
            id,
            CalendarDateKey.addDays('2026-12-19', -i),
          ),
      };

      final stats = HabitStreakEngine.computeStats(
        habit: habit,
        checkInsByDate: map,
        persistedMilestones: const <HabitMilestone>[],
        todayKey: '2026-12-19',
      );

      expect(stats.currentStreak, 7);
      expect(
        stats.qualifiedMilestoneTypes,
        contains(HabitMilestoneType.streak7),
      );
    });

    test('specific-weekday habit skips unscheduled off-days', () {
      final id = uuid.v7obj();
      final habit = Habit(
        id: id,
        title: 'Practice',
        category: 'Learning',
        scheduleType: HabitScheduleType.specificDays,
        targetPerPeriod: 1,
        targetWeekdays: '1,3,5', // Mon, Wed, Fri
      );
      // 2026-12-19 is Sat -> Fri(18), Wed(16), Mon(14)
      final map = <String, HabitCheckIn>{
        '2026-12-18': log(id, '2026-12-18'),
        '2026-12-16': log(id, '2026-12-16'),
        '2026-12-14': log(id, '2026-12-14'),
      };

      final stats = HabitStreakEngine.computeStats(
        habit: habit,
        checkInsByDate: map,
        persistedMilestones: const <HabitMilestone>[],
        todayKey: '2026-12-19',
      );

      expect(stats.currentStreak, 3);
      expect(stats.longestStreak, 3);
    });

    test(
      'weekly-quota habit keeps streak alive during in-progress week and resets on missed week',
      () {
        final id = uuid.v7obj();
        final habit = Habit(
          id: id,
          title: 'Strength',
          category: 'Health',
          scheduleType: HabitScheduleType.weekly,
          targetPerPeriod: 4,
        );
        final map = <String, HabitCheckIn>{
          // Current week (Dec 14–20): only 2 so far (in progress)
          '2026-12-15': log(id, '2026-12-15'),
          '2026-12-17': log(id, '2026-12-17'),
          // Previous week (Dec 7–13): 4 completed
          '2026-12-07': log(id, '2026-12-07'),
          '2026-12-09': log(id, '2026-12-09'),
          '2026-12-11': log(id, '2026-12-11'),
          '2026-12-13': log(id, '2026-12-13'),
          // Week before (Nov 30–Dec 6): 4 completed
          '2026-11-30': log(id, '2026-11-30'),
          '2026-12-01': log(id, '2026-12-01'),
          '2026-12-03': log(id, '2026-12-03'),
          '2026-12-05': log(id, '2026-12-05'),
          // Gap week (Nov 23–29): only 1
          '2026-11-25': log(id, '2026-11-25'),
        };

        final stats = HabitStreakEngine.computeStats(
          habit: habit,
          checkInsByDate: map,
          persistedMilestones: const <HabitMilestone>[],
          todayKey: '2026-12-19',
        );

        expect(stats.currentStreak, 2);
        expect(stats.longestStreak, 2);
      },
    );

    test(
      '52-week heatmap computes discrete 0..4 intensity levels and aggregate cells',
      () {
        expect(HabitStreakEngine.levelForRatio(0, completed: 0), 0);
        expect(HabitStreakEngine.levelForRatio(0.2, completed: 1), 1);
        expect(HabitStreakEngine.levelForRatio(0.4, completed: 2), 2);
        expect(HabitStreakEngine.levelForRatio(0.75, completed: 3), 3);
        expect(HabitStreakEngine.levelForRatio(1.0, completed: 4), 4);

        final h1 = Habit(
          id: uuid.v7obj(),
          title: 'H1',
          category: 'Engineering',
          scheduleType: HabitScheduleType.daily,
        );
        final h2 = Habit(
          id: uuid.v7obj(),
          title: 'H2',
          category: 'Health',
          scheduleType: HabitScheduleType.daily,
        );
        final h3 = Habit(
          id: uuid.v7obj(),
          title: 'H3',
          category: 'Learning',
          scheduleType: HabitScheduleType.daily,
        );
        final h4 = Habit(
          id: uuid.v7obj(),
          title: 'H4',
          category: 'Mindfulness',
          scheduleType: HabitScheduleType.daily,
        );

        final cells = HabitStreakEngine.buildHeatmap52Weeks(
          habits: <Habit>[h1, h2, h3, h4],
          checkInsByHabit: <UuidValue, Map<String, HabitCheckIn>>{
            h1.id!: <String, HabitCheckIn>{
              '2026-12-19': log(h1.id!, '2026-12-19'),
              '2026-12-18': log(h1.id!, '2026-12-18'),
            },
            h2.id!: <String, HabitCheckIn>{
              '2026-12-19': log(h2.id!, '2026-12-19'),
            },
            h3.id!: <String, HabitCheckIn>{
              '2026-12-19': log(h3.id!, '2026-12-19'),
            },
            h4.id!: <String, HabitCheckIn>{
              '2026-12-19': log(h4.id!, '2026-12-19'),
            },
          },
          todayKey: '2026-12-19',
        );

        expect(cells.length, greaterThanOrEqualTo(358));
        final todayCell = cells.firstWhere((c) => c.dateKey == '2026-12-19');
        final yesterdayCell = cells.firstWhere(
          (c) => c.dateKey == '2026-12-18',
        );
        expect(todayCell.level, 4);
        expect(yesterdayCell.level, 2); // 1/4 = 0.25 -> level 2
      },
    );
  });

  group('CsvExportService', () {
    test(
      'buildCsv starts with UTF-8 BOM and escapes commas, quotes, and Unicode',
      () {
        final controller = InMemoryHabitController(now: DateTime(2026, 12, 19));
        final csv = CsvExportService.buildCsv(controller);

        expect(csv.startsWith('\uFEFF'), isTrue);
        expect(csv, contains('habit_summary'));
        expect(csv, contains('check_in'));
        expect(csv, contains('Deep Work (2h)'));
        expect(CsvExportService.escapeField('a, "b"'), '"a, ""b"""');
        expect(CsvExportService.escapeField('plain'), 'plain');
      },
    );
  });
}
