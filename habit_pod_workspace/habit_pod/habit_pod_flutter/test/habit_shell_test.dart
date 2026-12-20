// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_pod/controllers/habit_controller.dart';
import 'package:habit_pod/screens/habit_shell.dart';
import 'package:habit_pod/theme/habit_theme.dart';

void main() {
  Widget buildSubject(HabitController controller) {
    return MaterialApp(
      theme: HabitTheme.dark,
      home: HabitShell(controller: controller),
    );
  }

  void setDesktopViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  group('HabitShell widget & state tests', () {
    testWidgets(
      'renders 3-pane desktop layout with Export CSV and demo habits',
      (
        tester,
      ) async {
        setDesktopViewport(tester);
        final controller = InMemoryHabitController(now: DateTime(2026, 12, 19));
        addTearDown(controller.dispose);

        await tester.pumpWidget(buildSubject(controller));
        await tester.pump();

        expect(find.text('HabitPod'), findsOneWidget);
        expect(find.text('Export CSV'), findsOneWidget);
        expect(find.text('52-Week Consistency'), findsOneWidget);
        expect(find.text('CURRENT STREAK'), findsOneWidget);
        expect(find.text('Deep Work (2h)'), findsWidgets);
      },
    );

    testWidgets(
      'filters habits via search input and clears empty state via CTA',
      (
        tester,
      ) async {
        setDesktopViewport(tester);
        final controller = InMemoryHabitController(now: DateTime(2026, 12, 19));
        addTearDown(controller.dispose);

        await tester.pumpWidget(buildSubject(controller));
        await tester.pump();

        await tester.enterText(find.byType(TextField).first, 'zzzz_no_match');
        await tester.pump();

        expect(find.text('No habits match your filter.'), findsOneWidget);
        expect(find.text('Clear filters'), findsOneWidget);

        await tester.tap(find.text('Clear filters'));
        await tester.pump();

        expect(controller.searchQuery, isEmpty);
        expect(find.text('Deep Work (2h)'), findsWidgets);
      },
    );

    testWidgets('shows archived empty state and returns to active habits', (
      tester,
    ) async {
      setDesktopViewport(tester);
      final controller = InMemoryHabitController(now: DateTime(2026, 12, 19));
      addTearDown(controller.dispose);

      await tester.pumpWidget(buildSubject(controller));
      await tester.pump();

      await tester.tap(find.text('Archived'));
      await tester.pump();

      expect(find.text('No archived habits.'), findsOneWidget);
      expect(find.text('No archived habits yet.'), findsOneWidget);

      await tester.tap(find.text('View active habits').first);
      await tester.pump();

      expect(controller.selectedCategory, HabitCategories.all);
      expect(find.text('Deep Work (2h)'), findsWidgets);
    });

    testWidgets('toggling a check-in updates completedTodayCount immediately', (
      tester,
    ) async {
      setDesktopViewport(tester);
      final controller = InMemoryHabitController(now: DateTime(2026, 12, 19));
      addTearDown(controller.dispose);

      await tester.pumpWidget(buildSubject(controller));
      await tester.pump();

      final habit = controller.todayHabits.first;
      final before = controller.completedTodayCount;

      await controller.toggleCheckIn(habit.id!, controller.today);
      await tester.pump();

      final after = controller.completedTodayCount;
      expect(after, isNot(equals(before)));
    });

    testWidgets('shows empty vault CTA when all habits are deleted', (
      tester,
    ) async {
      setDesktopViewport(tester);
      final controller = InMemoryHabitController(now: DateTime(2026, 12, 19));
      addTearDown(controller.dispose);
      for (final h in controller.allHabits.toList()) {
        await controller.deleteHabit(h.id!);
      }

      await tester.pumpWidget(buildSubject(controller));
      await tester.pump();

      expect(find.text('No habits yet.'), findsOneWidget);
      expect(find.text('No habits scheduled here yet.'), findsOneWidget);
      expect(find.text('New Habit'), findsWidgets);
    });
  });
}
