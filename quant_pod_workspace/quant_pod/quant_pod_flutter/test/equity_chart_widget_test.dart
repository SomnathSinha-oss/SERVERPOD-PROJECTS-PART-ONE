import 'dart:ui' show PointerDeviceKind;

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quant_pod/controllers/quant_pod_controller.dart';
import 'package:quant_pod/theme/quant_theme.dart';
import 'package:quant_pod/widgets/equity_chart_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: QuantTheme.darkTheme,
      home: Scaffold(
        body: SizedBox(
          width: 1000,
          height: 520,
          child: child,
        ),
      ),
    );
  }

  testWidgets('EquityChartView renders empty and 1-point datasets safely', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const EquityChartView(
          points: <EquityPoint>[],
          runCode: 'BT-000',
          symbol: 'EMPTY',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Run a backtest on a CSV with >= 2 rows'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      wrap(
        const EquityChartView(
          points: <EquityPoint>[
            EquityPoint(
              date: '2025-01-01',
              equity: 100000,
              drawdownPct: 0,
              benchmark: 100000,
            ),
          ],
          runCode: 'BT-001',
          symbol: 'SINGLE',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Run a backtest on a CSV with >= 2 rows'),
      findsOneWidget,
    );
  });

  testWidgets(
    'EquityChartView renders populated and flat series with hover crosshair',
    (tester) async {
      final populated = <EquityPoint>[
        const EquityPoint(
          date: '2025-01-01',
          equity: 100000,
          drawdownPct: 0.0,
          benchmark: 100000,
        ),
        const EquityPoint(
          date: '2025-01-02',
          equity: 104500,
          drawdownPct: 0.0,
          benchmark: 101200,
        ),
        const EquityPoint(
          date: '2025-01-03',
          equity: 99200,
          drawdownPct: -5.07,
          benchmark: 99800,
        ),
        const EquityPoint(
          date: '2025-01-04',
          equity: 108400,
          drawdownPct: 0.0,
          benchmark: 103100,
        ),
      ];

      await tester.pumpWidget(
        wrap(
          EquityChartView(
            points: populated,
            runCode: 'BT-101',
            symbol: 'NIFTY50',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BT-101'), findsOneWidget);
      expect(find.text('(NIFTY50)'), findsOneWidget);

      // Hover across chart area to trigger crosshair and floating tooltip.
      final gesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);

      final chartFinder = find.byType(EquityChartView);
      final center = tester.getCenter(chartFinder);
      await gesture.moveTo(center);
      await tester.pump();

      expect(find.text('BENCHMARK'), findsOneWidget);
      expect(find.text('DRAWDOWN'), findsOneWidget);

      // Flat zero-drawdown series should paint without NaN or assertion errors.
      final flat = List<EquityPoint>.generate(
        5,
        (i) => EquityPoint(
          date: '2025-02-0${i + 1}',
          equity: 100000,
          drawdownPct: 0.0,
          benchmark: 100000,
        ),
      );
      await tester.pumpWidget(
        wrap(
          EquityChartView(
            points: flat,
            runCode: 'BT-FLAT',
            symbol: 'FLAT',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('BT-FLAT'), findsOneWidget);
    },
  );
}
