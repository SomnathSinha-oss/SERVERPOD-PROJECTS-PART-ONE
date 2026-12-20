import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quant_pod/controllers/quant_pod_controller.dart';
import 'package:quant_pod/services/quant_engine.dart';
import 'package:quant_pod_client/quant_pod_client.dart';

void main() {
  group('QuantEngine CSV Parser', () {
    test('parses standard OHLCV headers and skips malformed/empty lines', () {
      const csv = '''
  date , open , high , low , close , volume

 2025-01-01 , 100.0 , 103.0 , 99.0 , 102.5 , 1500
 2025-01-02 , bad , 104.0 , 101.0 , not_a_number , 1600
 2025-01-03 , 102.5 , 106.0 , 102.0 , 105.0 , 2100
 malformed_single_col
 2025-01-04 , 105.0 , 107.0 , 104.0 , -5.0 , 1900
 2025-01-05 , 105.0 , 108.0 , 104.5 , 107.25 , 2400
''';

      final rows = QuantEngine.parseCsvRows(csv);
      expect(rows.length, 3);
      expect(rows[0].date, '2025-01-01');
      expect(rows[0].close, 102.5);
      expect(rows[0].open, 100.0);
      expect(rows[1].date, '2025-01-03');
      expect(rows[1].close, 105.0);
      expect(rows[2].date, '2025-01-05');
      expect(rows[2].close, 107.25);
    });

    test('parses operational date,value headers cleanly', () {
      const opsCsv = '''
date,value
2025-03-01, 412.5
2025-03-02, 425.0

2025-03-03, bad_row
2025-03-04, 418.25
''';
      final doc = QuantEngine.parseCsvDocument(opsCsv);
      expect(doc.isValid, isTrue);
      expect(doc.inferredDatasetType, 'operational_series');
      expect(doc.series.length, 3);
      expect(doc.series.first.date, '2025-03-01');
      expect(doc.series.first.close, 412.5);
      expect(doc.series.last.close, 418.25);
    });

    test('demo generators produce expected row counts', () {
      final niftyDoc = QuantEngine.parseCsvDocument(
        QuantEngine.generateNifty120Csv(),
      );
      final opsDoc = QuantEngine.parseCsvDocument(
        QuantEngine.generateOperational90Csv(),
      );
      expect(niftyDoc.series.length, 120);
      expect(niftyDoc.inferredDatasetType, 'market_ohlcv');
      expect(opsDoc.series.length, 90);
      expect(opsDoc.inferredDatasetType, 'operational_series');
    });
  });

  group('QuantEngine Technical Indicators', () {
    test('computeSma calculates simple moving averages accurately', () {
      final sma = QuantEngine.computeSma(<double>[10, 20, 30, 40, 50], 3);
      expect(sma[0], isNull);
      expect(sma[1], isNull);
      expect(sma[2], closeTo(20.0, 1e-9));
      expect(sma[3], closeTo(30.0, 1e-9));
      expect(sma[4], closeTo(40.0, 1e-9));
    });

    test('computeRsi computes exact Wilder smoothing values', () {
      // Synthetic 6-point series with period=3:
      // changes: +2, +2, -1 => initial avgGain=4/3, avgLoss=1/3 => RS=4 => RSI=80.0
      // bar 4 (+2): avgGain=(4/3*2 + 2)/3 = 14/9, avgLoss=(1/3*2 + 0)/3 = 2/9 => RS=7 => RSI=87.5
      // bar 5 (-3): avgGain=(14/9*2 + 0)/3 = 28/27, avgLoss=(2/9*2 + 3)/3 = 31/27 => RSI=100*(28/59)
      final synthetic = <double>[10, 12, 14, 13, 15, 12];
      final rsi = QuantEngine.computeRsi(synthetic, 3);
      expect(rsi[0], isNull);
      expect(rsi[1], isNull);
      expect(rsi[2], isNull);
      expect(rsi[3], closeTo(80.0, 1e-9));
      expect(rsi[4], closeTo(87.5, 1e-9));
      expect(rsi[5], closeTo(100.0 * (28.0 / 59.0), 1e-9));
    });

    test('computeRollingHighLow tracks rolling N-bar high and low', () {
      final hl = QuantEngine.computeRollingHighLow(
        <double>[10, 15, 12, 18, 11],
        3,
      );
      expect(hl.highs[1], isNull);
      expect(hl.highs[2], 15.0);
      expect(hl.lows[2], 10.0);
      expect(hl.highs[3], 18.0);
      expect(hl.lows[3], 12.0);
      expect(hl.highs[4], 18.0);
      expect(hl.lows[4], 11.0);
    });
  });

  group('QuantEngine Backtest Simulation & Edge Cases', () {
    StrategyRule buildStrategy(
      String ruleType,
      Map<String, dynamic> params, {
      double initialCapital = 100000.0,
      double positionSizePct = 100.0,
    }) {
      return StrategyRule(
        id: const Uuid().v7obj(),
        name: 'Test $ruleType',
        ruleType: ruleType,
        paramsJson: jsonEncode(params),
        initialCapital: initialCapital,
        positionSizePct: positionSizePct,
        updatedAt: DateTime.utc(2025, 1, 1),
      );
    }

    test('handles fewer rows than slowPeriod & zero-variance safely', () {
      final shortFlat = List<SeriesPoint>.generate(
        5,
        (i) => SeriesPoint(date: '2025-01-0${i + 1}', close: 100.0),
      );
      final result = QuantEngine.runBacktest(
        series: shortFlat,
        strategy: buildStrategy('sma_crossover', <String, dynamic>{
          'fastPeriod': 5,
          'slowPeriod': 20,
          'stopLossPct': 3.0,
          'takeProfitPct': 8.0,
          'feeBps': 10,
        }),
      );

      expect(result.run.sharpeRatio, 0.0);
      expect(result.run.maxDrawdownPct, 0.0);
      expect(result.run.totalTrades, 0);
      expect(result.run.winRatePct, 0.0);
      expect(result.run.finalEquity, 100000.0);
      expect(result.run.totalReturnPct.isFinite, isTrue);
    });

    test('verifies sma_crossover entry/exit and fee deduction', () {
      // Flat base for 4 bars, sharp rally to cross fast SMA(2) > slow SMA(4),
      // then drop to cross fast SMA(2) < slow SMA(4).
      final prices = <double>[100, 100, 100, 100, 112, 116, 118, 102, 98];
      final series = List<SeriesPoint>.generate(
        prices.length,
        (i) => SeriesPoint(date: '2025-02-0${i + 1}', close: prices[i]),
      );

      final zeroFee = QuantEngine.runBacktest(
        series: series,
        strategy: buildStrategy('sma_crossover', <String, dynamic>{
          'fastPeriod': 2,
          'slowPeriod': 4,
          'stopLossPct': 50.0,
          'takeProfitPct': 50.0,
          'feeBps': 0,
        }),
      );
      final withFee = QuantEngine.runBacktest(
        series: series,
        strategy: buildStrategy('sma_crossover', <String, dynamic>{
          'fastPeriod': 2,
          'slowPeriod': 4,
          'stopLossPct': 50.0,
          'takeProfitPct': 50.0,
          'feeBps': 50,
        }),
      );

      expect(zeroFee.trades, isNotEmpty);
      expect(zeroFee.trades.first.exitReason, 'signal');
      expect(withFee.run.finalEquity, lessThan(zeroFee.run.finalEquity));
    });

    test('enforces stop_loss and computes maxDrawdownPct accurately', () {
      // Entry at index 4 (110.0), then drops 20% to 88.0 -> triggers 10% stop_loss.
      final prices = <double>[100, 100, 100, 100, 110, 88, 90];
      final series = List<SeriesPoint>.generate(
        prices.length,
        (i) => SeriesPoint(date: '2025-03-0${i + 1}', close: prices[i]),
      );

      final result = QuantEngine.runBacktest(
        series: series,
        strategy: buildStrategy('sma_crossover', <String, dynamic>{
          'fastPeriod': 2,
          'slowPeriod': 4,
          'stopLossPct': 10.0,
          'takeProfitPct': 40.0,
          'feeBps': 0,
        }),
      );

      expect(result.trades.length, 1);
      expect(result.trades.first.exitReason, 'stop_loss');
      expect(result.trades.first.pnlPct, closeTo(-20.0, 1e-6));
      expect(result.run.maxDrawdownPct, closeTo(20.0, 1e-6));
    });

    test('enforces take_profit trigger accurately', () {
      // Entry at index 4 (110.0), rises to 132.0 (+20%) -> triggers 15% take_profit.
      final prices = <double>[100, 100, 100, 100, 110, 132, 132];
      final series = List<SeriesPoint>.generate(
        prices.length,
        (i) => SeriesPoint(date: '2025-04-0${i + 1}', close: prices[i]),
      );

      final result = QuantEngine.runBacktest(
        series: series,
        strategy: buildStrategy('sma_crossover', <String, dynamic>{
          'fastPeriod': 2,
          'slowPeriod': 4,
          'stopLossPct': 15.0,
          'takeProfitPct': 15.0,
          'feeBps': 0,
        }),
      );

      expect(result.trades.length, 1);
      expect(result.trades.first.exitReason, 'take_profit');
      expect(result.trades.first.pnlPct, closeTo(20.0, 1e-6));
      expect(result.run.finalEquity, closeTo(120000.0, 1e-4));
    });

    test('exports UTF-8 BOM CSV with all SimulatedTrade ledger columns', () {
      final trade = SimulatedTrade(
        runId: const Uuid().v7obj(),
        entryDate: '2025-01-05',
        exitDate: '2025-01-12',
        side: 'long',
        entryPrice: 100.0,
        exitPrice: 108.0,
        quantity: 50.0,
        pnlAmount: 400.0,
        pnlPct: 8.0,
        exitReason: 'take_profit',
      );
      final csv = CsvBacktestEngine.formatTradesCsv(
        runCode: 'BT-007',
        trades: <SimulatedTrade>[trade],
      );

      expect(csv.startsWith('\uFEFF'), isTrue);
      expect(
        csv,
        contains(
          'runCode,entryDate,exitDate,side,entryPrice,exitPrice,quantity,pnlAmount,pnlPct,exitReason',
        ),
      );
      expect(
        csv,
        contains(
          'BT-007,2025-01-05,2025-01-12,long,100.0000,108.0000,50.0000,400.00,8.00,take_profit',
        ),
      );
    });
  });
}
