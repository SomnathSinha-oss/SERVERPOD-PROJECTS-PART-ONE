import 'dart:convert';
import 'dart:math' as math;

import 'package:quant_pod_client/quant_pod_client.dart';

/// Single parsed observation from a market OHLCV or operational CSV series.
@immutable
class SeriesPoint {
  const SeriesPoint({
    required this.date,
    required this.close,
    this.open,
    this.high,
    this.low,
    this.volume,
  });

  final String date;
  final double? open;
  final double? high;
  final double? low;
  final double close;
  final double? volume;
}

/// Rolling N-period high/low envelopes computed over a price/value series.
@immutable
class RollingHighLow {
  const RollingHighLow({
    required this.highs,
    required this.lows,
  });

  final List<double?> highs;
  final List<double?> lows;
}

/// Equity and drawdown telemetry point stored in [BacktestRun.equityCurveJson].
@immutable
class EquityCurvePoint {
  const EquityCurvePoint({
    required this.date,
    required this.equity,
    required this.drawdownPct,
    required this.benchmark,
  });

  factory EquityCurvePoint.fromJson(Map<String, dynamic> json) {
    return EquityCurvePoint(
      date: json['date']?.toString() ?? '',
      equity: (json['equity'] as num?)?.toDouble() ?? 0.0,
      drawdownPct: (json['drawdownPct'] as num?)?.toDouble() ?? 0.0,
      benchmark: (json['benchmark'] as num?)?.toDouble() ?? 0.0,
    );
  }

  final String date;
  final double equity;
  final double drawdownPct;
  final double benchmark;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'date': date,
    'equity': double.parse(equity.toStringAsFixed(2)),
    'drawdownPct': double.parse(drawdownPct.toStringAsFixed(4)),
    'benchmark': double.parse(benchmark.toStringAsFixed(2)),
  };

  static List<EquityCurvePoint> decodeList(String rawJson) {
    if (rawJson.trim().isEmpty) return const <EquityCurvePoint>[];
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return const <EquityCurvePoint>[];
      return decoded
          .whereType<Map>()
          .map(
            (item) =>
                EquityCurvePoint.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(growable: false);
    } catch (_) {
      return const <EquityCurvePoint>[];
    }
  }
}

/// Full parsed CSV inspection output (headers, raw rows, and typed series).
@immutable
class CsvDocumentResult {
  const CsvDocumentResult({
    required this.headers,
    required this.rawRows,
    required this.series,
    required this.dateRangeStart,
    required this.dateRangeEnd,
    required this.inferredDatasetType,
    this.error,
  });

  final List<String> headers;
  final List<List<String>> rawRows;
  final List<SeriesPoint> series;
  final String dateRangeStart;
  final String dateRangeEnd;
  final String inferredDatasetType;
  final String? error;

  bool get isValid => error == null && headers.isNotEmpty && series.isNotEmpty;
}

/// Complete simulation output produced by [runBacktest].
@immutable
class BacktestSimulationResult {
  const BacktestSimulationResult({
    required this.run,
    required this.trades,
    required this.equityCurve,
  });

  final BacktestRun run;
  final List<SimulatedTrade> trades;
  final List<EquityCurvePoint> equityCurve;
}

/// Pure-Dart CSV parser, indicator library, and deterministic backtest engine.
abstract final class QuantEngine {
  static const Uuid _uuid = Uuid();

  /// Parses raw CSV text into typed [SeriesPoint] observations, trimming
  /// whitespace and skipping malformed or non-numeric rows cleanly.
  static List<SeriesPoint> parseCsvRows(String rawCsv) {
    return parseCsvDocument(rawCsv).series;
  }

  /// Parses [rawCsv] into headers, preview rows, and validated [SeriesPoint]s.
  static CsvDocumentResult parseCsvDocument(String rawCsv) {
    final lines = const LineSplitter()
        .convert(rawCsv.trim())
        .where((line) => line.trim().isNotEmpty)
        .toList(growable: false);

    if (lines.length < 2) {
      return const CsvDocumentResult(
        headers: <String>[],
        rawRows: <List<String>>[],
        series: <SeriesPoint>[],
        dateRangeStart: '-',
        dateRangeEnd: '-',
        inferredDatasetType: 'market_ohlcv',
        error: 'CSV must include a header row and at least 1 data row.',
      );
    }

    final headers = _splitCsvRow(lines.first);
    if (headers.isEmpty) {
      return const CsvDocumentResult(
        headers: <String>[],
        rawRows: <List<String>>[],
        series: <SeriesPoint>[],
        dateRangeStart: '-',
        dateRangeEnd: '-',
        inferredDatasetType: 'market_ohlcv',
        error: 'CSV header row is empty.',
      );
    }

    final dateIdx = _findColumnIndex(headers, const <String>[
      'date',
      'timestamp',
      'datetime',
      'time',
      'ts',
      'day',
    ]);
    final closeIdx = _findCloseOrValueIndex(headers, excludeIndex: dateIdx);
    if (closeIdx < 0) {
      return CsvDocumentResult(
        headers: headers,
        rawRows: const <List<String>>[],
        series: const <SeriesPoint>[],
        dateRangeStart: '-',
        dateRangeEnd: '-',
        inferredDatasetType: 'market_ohlcv',
        error: 'Could not detect a numeric close/value column.',
      );
    }

    final openIdx = _findColumnIndex(headers, const <String>['open']);
    final highIdx = _findColumnIndex(headers, const <String>['high']);
    final lowIdx = _findColumnIndex(headers, const <String>['low']);
    final volumeIdx = _findColumnIndex(headers, const <String>[
      'volume',
      'vol',
    ]);

    final rawRows = <List<String>>[];
    final series = <SeriesPoint>[];

    for (var i = 1; i < lines.length; i++) {
      final cells = _splitCsvRow(lines[i]);
      if (cells.isEmpty || closeIdx >= cells.length) continue;

      final closeVal = _parseDouble(cells[closeIdx]);
      if (closeVal == null || !closeVal.isFinite || closeVal <= 0) {
        continue;
      }

      final dateStr =
          (dateIdx >= 0 && dateIdx < cells.length && cells[dateIdx].isNotEmpty)
          ? cells[dateIdx]
          : 'Row ${series.length + 1}';

      rawRows.add(cells);
      series.add(
        SeriesPoint(
          date: dateStr,
          open: _optionalDouble(cells, openIdx),
          high: _optionalDouble(cells, highIdx),
          low: _optionalDouble(cells, lowIdx),
          close: closeVal,
          volume: _optionalDouble(cells, volumeIdx),
        ),
      );
    }

    if (series.isEmpty) {
      return CsvDocumentResult(
        headers: headers,
        rawRows: const <List<String>>[],
        series: const <SeriesPoint>[],
        dateRangeStart: '-',
        dateRangeEnd: '-',
        inferredDatasetType: 'market_ohlcv',
        error: 'No valid numeric data rows found in CSV.',
      );
    }

    final lowerHeaders = headers.map((h) => h.toLowerCase()).toSet();
    final isMarket =
        lowerHeaders.contains('close') ||
        (lowerHeaders.contains('open') && lowerHeaders.contains('high'));

    return CsvDocumentResult(
      headers: headers,
      rawRows: rawRows,
      series: series,
      dateRangeStart: series.first.date,
      dateRangeEnd: series.last.date,
      inferredDatasetType: isMarket ? 'market_ohlcv' : 'operational_series',
    );
  }

  /// Computes Simple Moving Average over [values] with window [period].
  /// Returns `null` for indices prior to `period - 1`.
  static List<double?> computeSma(List<double> values, int period) {
    final result = List<double?>.filled(values.length, null);
    if (period <= 0 || values.isEmpty) return result;

    var windowSum = 0.0;
    for (var i = 0; i < values.length; i++) {
      windowSum += values[i];
      if (i >= period) {
        windowSum -= values[i - period];
      }
      if (i >= period - 1) {
        result[i] = windowSum / period;
      }
    }
    return result;
  }

  /// Computes Relative Strength Index using Wilder's exponential smoothing.
  /// Returns `null` for indices prior to [period].
  static List<double?> computeRsi(List<double> values, int period) {
    final result = List<double?>.filled(values.length, null);
    if (period <= 0 || values.length <= period) return result;

    var gainSum = 0.0;
    var lossSum = 0.0;
    for (var i = 1; i <= period; i++) {
      final change = values[i] - values[i - 1];
      if (change >= 0) {
        gainSum += change;
      } else {
        lossSum += -change;
      }
    }

    var avgGain = gainSum / period;
    var avgLoss = lossSum / period;
    result[period] = _rsiFromAverages(avgGain, avgLoss);

    for (var i = period + 1; i < values.length; i++) {
      final change = values[i] - values[i - 1];
      final gain = change > 0 ? change : 0.0;
      final loss = change < 0 ? -change : 0.0;

      avgGain = ((avgGain * (period - 1)) + gain) / period;
      avgLoss = ((avgLoss * (period - 1)) + loss) / period;
      result[i] = _rsiFromAverages(avgGain, avgLoss);
    }

    return result;
  }

  static double _rsiFromAverages(double avgGain, double avgLoss) {
    if (avgLoss <= 1e-12) {
      return avgGain <= 1e-12 ? 50.0 : 100.0;
    }
    final rs = avgGain / avgLoss;
    return 100.0 - (100.0 / (1.0 + rs));
  }

  /// Computes rolling [period]-bar highs and lows over [values].
  /// Returns `null` for indices prior to `period - 1`.
  static RollingHighLow computeRollingHighLow(
    List<double> values,
    int period,
  ) {
    final highs = List<double?>.filled(values.length, null);
    final lows = List<double?>.filled(values.length, null);
    if (period <= 0 || values.isEmpty) {
      return RollingHighLow(highs: highs, lows: lows);
    }

    for (var i = period - 1; i < values.length; i++) {
      var maxVal = values[i];
      var minVal = values[i];
      final start = i - period + 1;
      for (var j = start; j < i; j++) {
        if (values[j] > maxVal) maxVal = values[j];
        if (values[j] < minVal) minVal = values[j];
      }
      highs[i] = maxVal;
      lows[i] = minVal;
    }

    return RollingHighLow(highs: highs, lows: lows);
  }

  /// Decodes a [StrategyRule.paramsJson] string safely with defaults.
  static Map<String, dynamic> decodeParams(String paramsJson) {
    try {
      final decoded = jsonDecode(paramsJson);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return <String, dynamic>{
      'fastPeriod': 5,
      'slowPeriod': 20,
      'stopLossPct': 3.0,
      'takeProfitPct': 8.0,
      'feeBps': 10,
    };
  }

  /// Runs a deterministic offline backtest of [strategy] over [series].
  static BacktestSimulationResult runBacktest({
    required List<SeriesPoint> series,
    required StrategyRule strategy,
    UuidValue? datasetId,
    UuidValue? runId,
    String runCode = 'BT-001',
  }) {
    final effectiveRunId = runId ?? _uuid.v7obj();
    final effectiveDatasetId = datasetId ?? _uuid.v7obj();
    final effectiveStrategyId = strategy.id ?? _uuid.v7obj();
    final initialCapital =
        strategy.initialCapital.isFinite && strategy.initialCapital >= 100.0
        ? strategy.initialCapital
        : math.max(
            100.0,
            strategy.initialCapital.isFinite
                ? strategy.initialCapital
                : 100000.0,
          );

    final validSeries = series
        .where((p) => p.close.isFinite && p.close > 0)
        .toList(growable: false);

    if (validSeries.length < 2) {
      final singlePoint = validSeries.isEmpty
          ? const <EquityCurvePoint>[]
          : <EquityCurvePoint>[
              EquityCurvePoint(
                date: validSeries.first.date,
                equity: initialCapital,
                drawdownPct: 0.0,
                benchmark: initialCapital,
              ),
            ];
      return BacktestSimulationResult(
        run: BacktestRun(
          id: effectiveRunId,
          datasetId: effectiveDatasetId,
          strategyId: effectiveStrategyId,
          runCode: runCode,
          initialCapital: initialCapital,
          finalEquity: initialCapital,
          totalReturnPct: 0.0,
          maxDrawdownPct: 0.0,
          sharpeRatio: 0.0,
          winRatePct: 0.0,
          totalTrades: 0,
          equityCurveJson: jsonEncode(
            singlePoint.map((e) => e.toJson()).toList(growable: false),
          ),
          executedAt: DateTime.now().toUtc(),
        ),
        trades: const <SimulatedTrade>[],
        equityCurve: singlePoint,
      );
    }

    final params = decodeParams(strategy.paramsJson);
    final fastPeriod = ((params['fastPeriod'] as num?)?.toInt() ?? 5).clamp(
      2,
      100,
    );
    final slowPeriod = ((params['slowPeriod'] as num?)?.toInt() ?? 20).clamp(
      fastPeriod + 1,
      250,
    );
    final stopLossPct = ((params['stopLossPct'] as num?)?.toDouble() ?? 3.0)
        .clamp(0.1, 95.0);
    final takeProfitPct = ((params['takeProfitPct'] as num?)?.toDouble() ?? 8.0)
        .clamp(
          0.1,
          500.0,
        );
    final feeBps = ((params['feeBps'] as num?)?.toDouble() ?? 10.0).clamp(
      0.0,
      500.0,
    );
    final oversold = ((params['oversold'] as num?)?.toDouble() ?? 32.0).clamp(
      5.0,
      49.0,
    );
    final overbought = ((params['overbought'] as num?)?.toDouble() ?? 68.0)
        .clamp(51.0, 95.0);
    final explicitLower = (params['lowerThreshold'] as num?)?.toDouble();
    final explicitUpper = (params['upperThreshold'] as num?)?.toDouble();

    final closes = validSeries.map((p) => p.close).toList(growable: false);
    final fastSma = computeSma(closes, fastPeriod);
    final slowSma = computeSma(closes, slowPeriod);
    final rsiSeries = computeRsi(closes, fastPeriod);
    final entryChannel = computeRollingHighLow(closes, slowPeriod);
    final exitChannel = computeRollingHighLow(closes, fastPeriod);

    final feeRate = feeBps / 10000.0;
    final allocFraction = (strategy.positionSizePct / 100.0).clamp(0.05, 1.0);

    var cash = initialCapital;
    var units = 0.0;
    var entryPrice = 0.0;
    var entryCost = 0.0;
    var entryDate = '';

    var peakEquity = initialCapital;
    var maxDrawdownPct = 0.0;
    final firstClose = closes.first;

    final equityCurve = <EquityCurvePoint>[];
    final trades = <SimulatedTrade>[];
    final barReturns = <double>[];
    var prevEquity = initialCapital;

    for (var i = 0; i < validSeries.length; i++) {
      final bar = validSeries[i];
      final price = bar.close;

      if (units > 0) {
        final pctMove = ((price - entryPrice) / entryPrice) * 100.0;
        String? exitReason;

        if (pctMove <= -stopLossPct) {
          exitReason = 'stop_loss';
        } else if (pctMove >= takeProfitPct) {
          exitReason = 'take_profit';
        } else if (_isExitSignal(
          ruleType: strategy.ruleType,
          index: i,
          closes: closes,
          fastSma: fastSma,
          slowSma: slowSma,
          rsiSeries: rsiSeries,
          exitChannel: exitChannel,
          overbought: overbought,
          explicitUpper: explicitUpper,
        )) {
          exitReason = 'signal';
        } else if (i == validSeries.length - 1) {
          exitReason = 'end_of_data';
        }

        if (exitReason != null) {
          final grossProceeds = units * price;
          final exitFee = grossProceeds * feeRate;
          final netProceeds = grossProceeds - exitFee;
          final pnlAmount = netProceeds - entryCost;
          final pnlPct = entryCost > 0 ? (pnlAmount / entryCost) * 100.0 : 0.0;

          trades.add(
            SimulatedTrade(
              id: _uuid.v7obj(),
              runId: effectiveRunId,
              entryDate: entryDate,
              exitDate: bar.date,
              side: 'long',
              entryPrice: entryPrice,
              exitPrice: price,
              quantity: units,
              pnlAmount: pnlAmount,
              pnlPct: pnlPct,
              exitReason: exitReason,
            ),
          );

          cash += netProceeds;
          units = 0.0;
          entryPrice = 0.0;
          entryCost = 0.0;
          entryDate = '';
        }
      } else if (i < validSeries.length - 1 &&
          _isEntrySignal(
            ruleType: strategy.ruleType,
            index: i,
            closes: closes,
            fastSma: fastSma,
            slowSma: slowSma,
            rsiSeries: rsiSeries,
            entryChannel: entryChannel,
            oversold: oversold,
            explicitLower: explicitLower,
          )) {
        final budget = cash * allocFraction;
        if (budget > 0) {
          final qty = budget / (price * (1.0 + feeRate));
          final totalOutlay = qty * price * (1.0 + feeRate);
          if (qty > 0 && totalOutlay <= cash + 1e-6) {
            cash = math.max(0.0, cash - totalOutlay);
            units = qty;
            entryPrice = price;
            entryCost = totalOutlay;
            entryDate = bar.date;
          }
        }
      }

      final equity = cash + (units * price);
      if (equity > peakEquity) peakEquity = equity;

      final drawdownPct = peakEquity > 0
          ? -((peakEquity - equity) / peakEquity) * 100.0
          : 0.0;
      if (drawdownPct < maxDrawdownPct) maxDrawdownPct = drawdownPct;

      if (i > 0 && prevEquity > 0) {
        barReturns.add((equity - prevEquity) / prevEquity);
      }
      prevEquity = equity;

      final benchmark = initialCapital * (price / firstClose);
      equityCurve.add(
        EquityCurvePoint(
          date: bar.date,
          equity: equity,
          drawdownPct: drawdownPct,
          benchmark: benchmark,
        ),
      );
    }

    final finalEquity = equityCurve.last.equity;
    final totalReturnPct =
        ((finalEquity - initialCapital) / initialCapital) * 100.0;
    final winningTrades = trades.where((t) => t.pnlAmount > 0).length;
    final winRatePct = trades.isEmpty
        ? 0.0
        : (winningTrades / trades.length) * 100.0;
    final sharpeRatio = _computeSharpeRatio(barReturns);

    final run = BacktestRun(
      id: effectiveRunId,
      datasetId: effectiveDatasetId,
      strategyId: effectiveStrategyId,
      runCode: runCode,
      initialCapital: initialCapital,
      finalEquity: finalEquity,
      totalReturnPct: totalReturnPct,
      maxDrawdownPct: maxDrawdownPct.abs(),
      sharpeRatio: sharpeRatio,
      winRatePct: winRatePct,
      totalTrades: trades.length,
      equityCurveJson: jsonEncode(
        equityCurve.map((point) => point.toJson()).toList(growable: false),
      ),
      executedAt: DateTime.now().toUtc(),
    );

    return BacktestSimulationResult(
      run: run,
      trades: trades,
      equityCurve: equityCurve,
    );
  }

  static bool _isEntrySignal({
    required String ruleType,
    required int index,
    required List<double> closes,
    required List<double?> fastSma,
    required List<double?> slowSma,
    required List<double?> rsiSeries,
    required RollingHighLow entryChannel,
    required double oversold,
    required double? explicitLower,
  }) {
    if (index < 1) return false;

    switch (ruleType) {
      case 'sma_crossover':
        final fast = fastSma[index];
        final slow = slowSma[index];
        final prevFast = fastSma[index - 1];
        final prevSlow = slowSma[index - 1];
        if (fast == null || slow == null) return false;
        if (prevFast != null && prevSlow != null) {
          return prevFast <= prevSlow && fast > slow;
        }
        return fast > slow;

      case 'rsi_mean_reversion':
        final rsi = rsiSeries[index];
        return rsi != null && rsi < oversold;

      case 'breakout_channel':
        final prevHigh = entryChannel.highs[index - 1];
        return prevHigh != null && closes[index] > prevHigh;

      case 'threshold_trigger':
        if (explicitLower != null) {
          return closes[index - 1] >= explicitLower &&
              closes[index] < explicitLower;
        }
        final fast = fastSma[index];
        final slow = slowSma[index];
        if (fast == null || slow == null) return false;
        return fast > slow * 1.006;

      default:
        return false;
    }
  }

  static bool _isExitSignal({
    required String ruleType,
    required int index,
    required List<double> closes,
    required List<double?> fastSma,
    required List<double?> slowSma,
    required List<double?> rsiSeries,
    required RollingHighLow exitChannel,
    required double overbought,
    required double? explicitUpper,
  }) {
    if (index < 1) return false;

    switch (ruleType) {
      case 'sma_crossover':
        final fast = fastSma[index];
        final slow = slowSma[index];
        if (fast == null || slow == null) return false;
        return fast < slow;

      case 'rsi_mean_reversion':
        final rsi = rsiSeries[index];
        return rsi != null && rsi > overbought;

      case 'breakout_channel':
        final prevLow = exitChannel.lows[index - 1];
        return prevLow != null && closes[index] < prevLow;

      case 'threshold_trigger':
        if (explicitUpper != null) {
          return closes[index] > explicitUpper;
        }
        final fast = fastSma[index];
        final slow = slowSma[index];
        if (fast == null || slow == null) return false;
        return fast < slow * 0.996;

      default:
        return false;
    }
  }

  static double _computeSharpeRatio(List<double> returns) {
    if (returns.length < 2) return 0.0;
    final mean = returns.reduce((a, b) => a + b) / returns.length;
    var varianceSum = 0.0;
    for (final r in returns) {
      final diff = r - mean;
      varianceSum += diff * diff;
    }
    final variance = varianceSum / (returns.length - 1);
    if (variance <= 1e-12) return 0.0;
    final stdDev = math.sqrt(variance);
    if (stdDev <= 1e-9) return 0.0;
    final sharpe = (mean / stdDev) * math.sqrt(252);
    return sharpe.isFinite ? sharpe : 0.0;
  }

  /// Generates 120 sessions of realistic NIFTY50 OHLCV demo CSV data.
  static String generateNifty120Csv() {
    final startDate = DateTime(2025, 1, 2);
    final buffer = StringBuffer('date,open,high,low,close,volume\n');
    var price = 23420.0;
    var dayOffset = 0;
    var sessions = 0;

    while (sessions < 120) {
      final dt = startDate.add(Duration(days: dayOffset));
      dayOffset++;
      if (dt.weekday == DateTime.saturday || dt.weekday == DateTime.sunday) {
        continue;
      }
      final dateStr =
          '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

      final cycle =
          math.sin(sessions * 0.22) * 0.015 + math.cos(sessions * 0.08) * 0.011;
      final drift = 0.0016;
      final open = price;
      final close = math.max(1000.0, price * (1.0 + drift + cycle * 0.55));
      final high = math.max(open, close) * 1.0065;
      final low = math.min(open, close) * 0.9938;
      final volume = 140000 + ((sessions * 9137) % 95000);

      buffer.writeln(
        '$dateStr,${open.toStringAsFixed(2)},${high.toStringAsFixed(2)},'
        '${low.toStringAsFixed(2)},${close.toStringAsFixed(2)},$volume',
      );
      price = close;
      sessions++;
    }
    return buffer.toString();
  }

  /// Generates 90 days of operational Server Latency & Cost Index CSV data.
  static String generateOperational90Csv() {
    final startDate = DateTime(2025, 3, 1);
    final buffer = StringBuffer('timestamp,value,latency_ms,cost_usd\n');
    var indexValue = 420.0;

    for (var i = 0; i < 90; i++) {
      final dt = startDate.add(Duration(days: i));
      final dateStr =
          '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
      final wave = math.sin(i * 0.28) * 16.0 + math.cos(i * 0.11) * 10.5;
      indexValue = math.max(150.0, indexValue + 1.35 + wave * 0.35);
      final latencyMs = (24.0 + math.sin(i * 0.45).abs() * 14.0)
          .toStringAsFixed(1);
      final costUsd = (indexValue * 0.38).toStringAsFixed(2);
      buffer.writeln(
        '$dateStr,${indexValue.toStringAsFixed(2)},$latencyMs,$costUsd',
      );
    }
    return buffer.toString();
  }

  static List<String> _splitCsvRow(String row) {
    final result = <String>[];
    final current = StringBuffer();
    var inQuotes = false;

    for (var i = 0; i < row.length; i++) {
      final ch = row[i];
      if (ch == '"') {
        if (inQuotes && i + 1 < row.length && row[i + 1] == '"') {
          current.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        result.add(current.toString().trim());
        current.clear();
      } else {
        current.write(ch);
      }
    }
    result.add(current.toString().trim());
    return result;
  }

  static int _findColumnIndex(List<String> headers, List<String> candidates) {
    for (final candidate in candidates) {
      for (var i = 0; i < headers.length; i++) {
        if (headers[i].trim().toLowerCase() == candidate) {
          return i;
        }
      }
    }
    for (final candidate in candidates) {
      for (var i = 0; i < headers.length; i++) {
        if (headers[i].trim().toLowerCase().contains(candidate)) {
          return i;
        }
      }
    }
    return -1;
  }

  static int _findCloseOrValueIndex(
    List<String> headers, {
    required int excludeIndex,
  }) {
    const preferred = <String>[
      'close',
      'adj close',
      'adj_close',
      'value',
      'price',
      'throughput',
      'throughput_units',
      'latency_ms',
    ];
    for (final candidate in preferred) {
      for (var i = 0; i < headers.length; i++) {
        if (i == excludeIndex) continue;
        if (headers[i].trim().toLowerCase() == candidate) {
          return i;
        }
      }
    }
    for (var i = 0; i < headers.length; i++) {
      if (i != excludeIndex) return i;
    }
    return -1;
  }

  static double? _optionalDouble(List<String> cells, int index) {
    if (index < 0 || index >= cells.length) return null;
    return _parseDouble(cells[index]);
  }

  static double? _parseDouble(String raw) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    return double.tryParse(cleaned);
  }
}
