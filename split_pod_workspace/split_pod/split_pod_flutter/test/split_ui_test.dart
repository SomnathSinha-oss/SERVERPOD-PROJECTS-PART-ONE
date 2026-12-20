// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:split_pod/controllers/split_pod_controller.dart';
import 'package:split_pod/models/split_types.dart';
import 'package:split_pod/screens/split_shell.dart';
import 'package:split_pod/theme/split_theme.dart';
import 'package:split_pod/widgets/expense_modal.dart';
import 'package:split_pod/widgets/right_inspector_panel.dart';

/// Empty controller for verifying zero-group and zero-expense CTAs.
class _EmptyController extends InMemorySplitPodController {
  Future<void> clearAll() async {
    for (final g in [...groups]) {
      if (g.id != null) await deleteGroup(g.id!);
    }
  }
}

void main() {
  Widget wrapApp(Widget child) {
    return MaterialApp(
      theme: ThemeData.dark(useMaterial3: true),
      home: child,
    );
  }

  testWidgets(
    'Empty workspace renders Welcome state and Create First Group CTA',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = _EmptyController();
      await controller.clearAll();
      addTearDown(controller.dispose);

      await tester.pumpWidget(wrapApp(SplitShell(controller: controller)));
      await tester.pumpAndSettle();

      expect(find.text('Welcome to SplitPod'), findsOneWidget);
      expect(find.text('Create First Group'), findsOneWidget);
    },
  );

  testWidgets('Empty group shows Add First Expense CTA and All Settled Up!', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = _EmptyController();
    await controller.clearAll();
    final group = await controller.createGroup(
      name: 'Fresh Group',
      currencyCode: 'INR',
      initialMemberNames: ['Aarav'],
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(wrapApp(SplitShell(controller: controller)));
    await tester.pumpAndSettle();

    expect(find.text('No expenses yet in ${group.name}'), findsOneWidget);
    expect(find.text('Add First Expense'), findsOneWidget);
    expect(find.textContaining('All Settled Up!'), findsWidgets);
  });

  testWidgets('Feed search filtering shows Clear Filters CTA on no match', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final controller = InMemorySplitPodController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(wrapApp(SplitShell(controller: controller)));
    await tester.pumpAndSettle();

    final searchField = find.widgetWithText(
      TextField,
      'Search feed or receipt notes…',
    );
    expect(searchField, findsOneWidget);

    await tester.enterText(searchField, 'zzznomatch999');
    await tester.pumpAndSettle();

    expect(
      find.text('No entries match your active filters.'),
      findsOneWidget,
    );
    expect(find.text('Clear Filters'), findsOneWidget);

    await tester.tap(find.text('Clear Filters'));
    await tester.pumpAndSettle();

    expect(find.text('Sea Breeze Villa (3 nights)'), findsOneWidget);
  });

  testWidgets(
    'Expense modal validates Exact Amounts and Percentages live sums',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final controller = _EmptyController();
      await controller.clearAll();
      final group = await controller.createGroup(
        name: 'Validation Pod',
        currencyCode: 'INR',
        initialMemberNames: ['Aarav'],
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        wrapApp(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => showExpenseModal(
                    context,
                    controller: controller,
                    group: group,
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Enter title and ₹100.00 total.
      await tester.enterText(
        find.widgetWithText(TextField, 'Expense Title'),
        'Lunch',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Total (INR)'),
        '100',
      );
      await tester.pumpAndSettle();

      // Switch to Exact Amounts (auto-fills 50/50 -> valid).
      await tester.tap(find.text('Exact Amounts'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Exact match'), findsOneWidget);

      // Overwrite first member to 30 -> ₹20 remaining -> invalid.
      final exactFields = find.widgetWithText(TextField, '0.00');
      await tester.enterText(exactFields.at(1), '30');
      await tester.pumpAndSettle();
      expect(find.textContaining('remaining to allocate'), findsOneWidget);

      final saveBtn = find.widgetWithText(ElevatedButton, 'Save Expense');
      expect(tester.widget<ElevatedButton>(saveBtn).onPressed, isNull);

      // Fix second member to 70 -> valid again.
      await tester.enterText(exactFields.at(2), '70');
      await tester.pumpAndSettle();
      expect(find.textContaining('Exact match'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(saveBtn).onPressed, isNotNull);

      // Switch to Percentages and test mismatch -> 100% validation.
      await tester.tap(find.text('Percentages'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Exact match'), findsOneWidget);

      final pctFields = find.widgetWithText(TextField, '0');
      await tester.enterText(pctFields.first, '80');
      await tester.pumpAndSettle();
      expect(find.textContaining('over 100%'), findsOneWidget);
      expect(tester.widget<ElevatedButton>(saveBtn).onPressed, isNull);
    },
  );

  testWidgets(
    'RightInspectorPanel renders All Settled Up when no debts exist',
    (tester) async {
      final controller = _EmptyController();
      await controller.clearAll();
      final group = await controller.createGroup(
        name: 'Settled Pod',
        currencyCode: 'INR',
        initialMemberNames: ['Meera'],
      );
      addTearDown(controller.dispose);

      final members = controller.membersForGroup(group.id!);
      const summary = GroupBalanceSummary(
        memberBalances: {},
        simplifiedDebts: [],
        totalSpentCents: 0,
        activeMemberNetCents: 0,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(useMaterial3: true).copyWith(
            extensions: const [SplitThemeExtension.dark],
          ),
          home: Scaffold(
            body: RightInspectorPanel(
              group: group,
              members: members,
              summary: summary,
              onSettleDebt: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('All Settled Up!'), findsWidgets);
    },
  );
}
