// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:quant_pod/controllers/quant_pod_controller.dart';
import 'package:quant_pod/main.dart';
import 'package:quant_pod/theme/quant_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  test('QuantTheme darkTheme defines terminal palette and tabular mono', () {
    final theme = QuantTheme.darkTheme;

    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, const Color(0xFF0B0E14));
    expect(theme.colorScheme.surface, const Color(0xFF121722));
    expect(theme.colorScheme.surfaceContainer, const Color(0xFF181F2E));
    expect(theme.dividerColor, const Color(0xFF242D40));

    final palette = theme.extension<QuantTerminalPalette>();
    expect(palette, isNotNull);
    expect(palette!.emerald, QuantColors.emerald);
    expect(palette.crimson, QuantColors.crimson);
    expect(palette.amber, QuantColors.amber);
    expect(palette.cyan, QuantColors.cyan);

    final monoStyle = QuantTypography.mono();
    expect(
      monoStyle.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
    expect(QuantTypography.pnlColor(12.5), QuantColors.emerald);
    expect(QuantTypography.pnlColor(-4.2), QuantColors.crimson);
  });

  testWidgets(
    'QuantShell renders workspace, tabs, and runs backtest on R shortcut',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = LocalQuantPodController();
      final initialRunCount = controller.runs.length;

      await tester.pumpWidget(QuantPodApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('QUANTPOD'), findsOneWidget);
      expect(find.text('Backtest Studio'), findsOneWidget);
      expect(find.text('FINAL EQUITY'), findsOneWidget);
      expect(find.text('SIMULATED TRADE LEDGER'), findsOneWidget);

      // Press R to execute a backtest immediately.
      await tester.sendKeyEvent(LogicalKeyboardKey.keyR);
      await tester.pumpAndSettle();
      expect(controller.runs.length, initialRunCount + 1);

      // Switch to Datasets tab.
      await tester.tap(find.text('Datasets'));
      await tester.pumpAndSettle();
      expect(find.textContaining('DATASET INSPECTOR:'), findsOneWidget);

      // Switch to Strategies tab.
      await tester.tap(find.text('Strategies'));
      await tester.pumpAndSettle();
      expect(find.textContaining('STRATEGY RULE BUILDER'), findsOneWidget);

      // Switch to Run History & Compare tab.
      await tester.tap(find.text('Run History & Compare'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('RUN HISTORY & STRATEGY COMPARISON'),
        findsOneWidget,
      );

      // Ctrl+U opens Upload CSV modal, Esc closes it.
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyU);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.text('Import Local CSV Dataset'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Import Local CSV Dataset'), findsNothing);
    },
  );

  testWidgets(
    'QuantShell remains responsive without overflow on narrow viewports',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(780, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = LocalQuantPodController();
      await tester.pumpWidget(QuantPodApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
      expect(find.text('FINAL EQUITY'), findsOneWidget);
    },
  );
}
