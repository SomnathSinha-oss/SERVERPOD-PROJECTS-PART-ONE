import 'dart:convert';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:quant_pod_client/quant_pod_client.dart';

import '../services/quant_engine.dart';

/// Connectivity / CRDT replication status displayed in the sidebar pill.
enum SyncConnectionStatus {
  offline,
  syncing,
  synced,
}

/// Primary workspace navigation tabs in the QuantPod terminal shell.
enum QuantWorkspaceTab {
  studio,
  datasets,
  strategies,
  compare,
}

/// Supported backtest strategy rule engines.
enum StrategyRuleType {
  smaCrossover('sma_crossover', 'SMA Crossover'),
  rsiMeanReversion('rsi_mean_reversion', 'RSI Mean Reversion'),
  breakoutChannel('breakout_channel', 'Breakout Channel'),
  thresholdTrigger('threshold_trigger', 'Threshold Trigger');

  const StrategyRuleType(this.id, this.label);

  final String id;
  final String label;

  static StrategyRuleType fromId(String id) {
    return StrategyRuleType.values.firstWhere(
      (value) => value.id == id,
      orElse: () => StrategyRuleType.smaCrossover,
    );
  }
}

/// Type alias preserving [EquityPoint] references across chart widgets.
typedef EquityPoint = EquityCurvePoint;

/// Parsed metadata and preview rows extracted from raw CSV text.
@immutable
class ParsedCsvPreview {
  const ParsedCsvPreview({
    required this.headers,
    required this.rows,
    required this.rowCount,
    required this.dateRangeStart,
    required this.dateRangeEnd,
    required this.inferredType,
    this.error,
  });

  final List<String> headers;
  final List<List<String>> rows;
  final int rowCount;
  final String dateRangeStart;
  final String dateRangeEnd;
  final String inferredType;
  final String? error;

  bool get isValid => error == null && headers.isNotEmpty && rowCount > 0;
}

/// Clean controller contract separating the QuantPod UI from storage/sync.
abstract class QuantPodController extends ChangeNotifier {
  QuantWorkspaceTab get activeTab;
  SyncConnectionStatus get syncStatus;
  String? get statusMessage;
  bool get isRunningBacktest;
  bool get isAuthenticated;
  String? get syncError;

  List<CsvDataset> get datasets;
  List<StrategyRule> get strategies;
  List<BacktestRun> get runs;
  List<SimulatedTrade> get activeTrades;

  CsvDataset? get selectedDataset;
  StrategyRule? get selectedStrategy;
  BacktestRun? get activeRun;
  List<EquityPoint> get activeEquityCurve;

  void selectTab(QuantWorkspaceTab tab);
  void selectDataset(CsvDataset dataset);
  void selectStrategy(StrategyRule strategy);

  Future<void> retrySync();
  Future<void> signOut();

  ParsedCsvPreview parseCsvPreview(String rawCsv);

  Future<CsvDataset> uploadCsvDataset({
    required String name,
    required String symbol,
    required String datasetType,
    required String rawCsvContent,
  });

  Future<void> deleteDataset(CsvDataset dataset);

  Future<StrategyRule> saveStrategyRule({
    UuidValue? existingId,
    required String name,
    required String ruleType,
    required Map<String, dynamic> params,
    required double initialCapital,
    required double positionSizePct,
    String? description,
  });

  Future<void> updateActiveStrategyParameters({
    required Map<String, dynamic> params,
    required double initialCapital,
  });

  Future<BacktestRun?> runBacktest({
    Map<String, dynamic>? overrideParams,
    double? overrideInitialCapital,
  });

  Future<void> loadBacktestRun(BacktestRun run);

  String buildTradesCsvExport();
}

/// Shared adapter helpers delegating CSV preview and backtesting to [QuantEngine].
abstract final class CsvBacktestEngine {
  static ParsedCsvPreview parseCsvPreview(String rawCsv) {
    final doc = QuantEngine.parseCsvDocument(rawCsv);
    return ParsedCsvPreview(
      headers: doc.headers,
      rows: doc.rawRows,
      rowCount: doc.series.length,
      dateRangeStart: doc.dateRangeStart,
      dateRangeEnd: doc.dateRangeEnd,
      inferredType: doc.inferredDatasetType,
      error: doc.error,
    );
  }

  static Map<String, dynamic> decodeParams(String paramsJson) =>
      QuantEngine.decodeParams(paramsJson);

  static BacktestSimulationResult simulate({
    required UuidValue runId,
    required String runCode,
    required CsvDataset dataset,
    required StrategyRule strategy,
  }) {
    final series = QuantEngine.parseCsvRows(dataset.rawCsvContent);
    return QuantEngine.runBacktest(
      series: series,
      strategy: strategy,
      datasetId: dataset.id,
      runId: runId,
      runCode: runCode,
    );
  }

  static String formatTradesCsv({
    required String runCode,
    required List<SimulatedTrade> trades,
  }) {
    // Prefix UTF-8 BOM so Microsoft Excel on Windows opens Unicode CSV cleanly.
    final buffer = StringBuffer('\uFEFF')
      ..writeln(
        'runCode,entryDate,exitDate,side,entryPrice,exitPrice,quantity,pnlAmount,pnlPct,exitReason',
      );
    for (final trade in trades) {
      buffer.writeln(
        '${_escapeCsv(runCode)},${_escapeCsv(trade.entryDate)},'
        '${_escapeCsv(trade.exitDate)},${_escapeCsv(trade.side)},'
        '${trade.entryPrice.toStringAsFixed(4)},'
        '${trade.exitPrice.toStringAsFixed(4)},'
        '${trade.quantity.toStringAsFixed(4)},'
        '${trade.pnlAmount.toStringAsFixed(2)},'
        '${trade.pnlPct.toStringAsFixed(2)},'
        '${_escapeCsv(trade.exitReason)}',
      );
    }
    return buffer.toString();
  }

  static String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }
}

/// In-memory [QuantPodController] implementation used in widget tests and
/// non-SQLite harnesses.
class LocalQuantPodController extends QuantPodController {
  LocalQuantPodController() {
    _seedInitialWorkspace();
  }

  static const Uuid _uuid = Uuid();

  QuantWorkspaceTab _activeTab = QuantWorkspaceTab.studio;
  SyncConnectionStatus _syncStatus = SyncConnectionStatus.offline;
  String? _statusMessage;
  String? _syncError;
  bool _isRunningBacktest = false;

  final List<CsvDataset> _datasets = <CsvDataset>[];
  final List<StrategyRule> _strategies = <StrategyRule>[];
  final List<BacktestRun> _runs = <BacktestRun>[];
  final Map<String, List<SimulatedTrade>> _tradesByRunId =
      <String, List<SimulatedTrade>>{};

  UuidValue? _selectedDatasetId;
  UuidValue? _selectedStrategyId;
  UuidValue? _activeRunId;
  int _runSequence = 1;

  @override
  QuantWorkspaceTab get activeTab => _activeTab;

  @override
  SyncConnectionStatus get syncStatus => _syncStatus;

  @override
  String? get statusMessage => _statusMessage;

  @override
  bool get isRunningBacktest => _isRunningBacktest;

  @override
  bool get isAuthenticated => false;

  @override
  String? get syncError => _syncError;

  @override
  List<CsvDataset> get datasets => List<CsvDataset>.unmodifiable(_datasets);

  @override
  List<StrategyRule> get strategies =>
      List<StrategyRule>.unmodifiable(_strategies);

  @override
  List<BacktestRun> get runs => List<BacktestRun>.unmodifiable(_runs);

  @override
  CsvDataset? get selectedDataset => _findDataset(_selectedDatasetId);

  @override
  StrategyRule? get selectedStrategy => _findStrategy(_selectedStrategyId);

  @override
  BacktestRun? get activeRun => _findRun(_activeRunId);

  @override
  List<SimulatedTrade> get activeTrades {
    final run = activeRun;
    if (run?.id == null) return const <SimulatedTrade>[];
    return List<SimulatedTrade>.unmodifiable(
      _tradesByRunId[run!.id!.uuid] ?? const <SimulatedTrade>[],
    );
  }

  @override
  List<EquityPoint> get activeEquityCurve {
    final run = activeRun;
    if (run == null) return const <EquityPoint>[];
    return EquityCurvePoint.decodeList(run.equityCurveJson);
  }

  CsvDataset? _findDataset(UuidValue? id) {
    if (id == null) return null;
    for (final item in _datasets) {
      if (item.id == id) return item;
    }
    return null;
  }

  StrategyRule? _findStrategy(UuidValue? id) {
    if (id == null) return null;
    for (final item in _strategies) {
      if (item.id == id) return item;
    }
    return null;
  }

  BacktestRun? _findRun(UuidValue? id) {
    if (id == null) return null;
    for (final item in _runs) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  void selectTab(QuantWorkspaceTab tab) {
    if (_activeTab == tab) return;
    _activeTab = tab;
    notifyListeners();
  }

  @override
  void selectDataset(CsvDataset dataset) {
    _selectedDatasetId = dataset.id;
    notifyListeners();
  }

  @override
  void selectStrategy(StrategyRule strategy) {
    _selectedStrategyId = strategy.id;
    notifyListeners();
  }

  @override
  Future<void> retrySync() async {
    if (_syncStatus == SyncConnectionStatus.syncing) return;
    _syncStatus = SyncConnectionStatus.syncing;
    _statusMessage = 'Synchronizing CRDT space with Serverpod...';
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    _syncStatus = SyncConnectionStatus.synced;
    _statusMessage = 'CRDT local workspace verified';
    notifyListeners();
  }

  @override
  Future<void> signOut() async {
    _syncStatus = SyncConnectionStatus.offline;
    _statusMessage = 'Signed out (Offline mode)';
    notifyListeners();
  }

  @override
  ParsedCsvPreview parseCsvPreview(String rawCsv) =>
      CsvBacktestEngine.parseCsvPreview(rawCsv);

  @override
  Future<CsvDataset> uploadCsvDataset({
    required String name,
    required String symbol,
    required String datasetType,
    required String rawCsvContent,
  }) async {
    final preview = parseCsvPreview(rawCsvContent);
    if (!preview.isValid) {
      throw FormatException(preview.error ?? 'Invalid CSV payload.');
    }

    final now = DateTime.now().toUtc();
    final uniqueName = _dedupeDatasetName(name.trim());
    final dataset = CsvDataset(
      id: _uuid.v7obj(),
      name: uniqueName,
      symbol: symbol.trim().isEmpty ? 'CUSTOM' : symbol.trim().toUpperCase(),
      datasetType: datasetType,
      rowCount: preview.rowCount,
      dateRangeStart: preview.dateRangeStart,
      dateRangeEnd: preview.dateRangeEnd,
      columnsJson: jsonEncode(preview.headers),
      rawCsvContent: rawCsvContent.trim(),
      createdAt: now,
      updatedAt: now,
    );
    _datasets.insert(0, dataset);
    _selectedDatasetId = dataset.id;
    _statusMessage = 'Loaded ${dataset.symbol} (${dataset.rowCount} rows)';
    notifyListeners();
    return dataset;
  }

  @override
  Future<void> deleteDataset(CsvDataset dataset) async {
    _datasets.removeWhere((item) => item.id == dataset.id);
    if (_selectedDatasetId == dataset.id) {
      _selectedDatasetId = _datasets.isNotEmpty ? _datasets.first.id : null;
    }
    notifyListeners();
  }

  @override
  Future<StrategyRule> saveStrategyRule({
    UuidValue? existingId,
    required String name,
    required String ruleType,
    required Map<String, dynamic> params,
    required double initialCapital,
    required double positionSizePct,
    String? description,
  }) async {
    final now = DateTime.now().toUtc();
    final index = existingId == null
        ? -1
        : _strategies.indexWhere((s) => s.id == existingId);
    if (index >= 0) {
      final updated = _strategies[index].copyWith(
        name: name.trim(),
        ruleType: ruleType,
        paramsJson: jsonEncode(params),
        initialCapital: initialCapital,
        positionSizePct: positionSizePct,
        description: description?.trim().isEmpty ?? true
            ? null
            : description!.trim(),
        updatedAt: now,
      );
      _strategies[index] = updated;
      _selectedStrategyId = updated.id;
      _statusMessage = 'Updated strategy ${updated.name}';
      notifyListeners();
      return updated;
    }

    final created = StrategyRule(
      id: _uuid.v7obj(),
      name: _dedupeStrategyName(name.trim()),
      ruleType: ruleType,
      paramsJson: jsonEncode(params),
      initialCapital: initialCapital,
      positionSizePct: positionSizePct,
      description: description?.trim().isEmpty ?? true
          ? null
          : description!.trim(),
      updatedAt: now,
    );
    _strategies.insert(0, created);
    _selectedStrategyId = created.id;
    _statusMessage = 'Created strategy ${created.name}';
    notifyListeners();
    return created;
  }

  @override
  Future<void> updateActiveStrategyParameters({
    required Map<String, dynamic> params,
    required double initialCapital,
  }) async {
    final current = selectedStrategy;
    if (current == null) return;
    final index = _strategies.indexWhere((s) => s.id == current.id);
    if (index < 0) return;

    _strategies[index] = current.copyWith(
      paramsJson: jsonEncode(params),
      initialCapital: initialCapital,
      updatedAt: DateTime.now().toUtc(),
    );
    notifyListeners();
  }

  @override
  Future<BacktestRun?> runBacktest({
    Map<String, dynamic>? overrideParams,
    double? overrideInitialCapital,
  }) async {
    final dataset = selectedDataset;
    final strategy = selectedStrategy;
    if (dataset == null || strategy == null) return null;

    _isRunningBacktest = true;
    notifyListeners();

    try {
      var effectiveStrategy = strategy;
      if (overrideParams != null || overrideInitialCapital != null) {
        effectiveStrategy = strategy.copyWith(
          paramsJson: overrideParams != null
              ? jsonEncode(overrideParams)
              : strategy.paramsJson,
          initialCapital: overrideInitialCapital ?? strategy.initialCapital,
          updatedAt: DateTime.now().toUtc(),
        );
        final index = _strategies.indexWhere((s) => s.id == strategy.id);
        if (index >= 0) {
          _strategies[index] = effectiveStrategy;
        }
      }

      final runCode = 'BT-${_runSequence.toString().padLeft(3, '0')}';
      _runSequence++;

      final simulated = CsvBacktestEngine.simulate(
        runId: _uuid.v7obj(),
        runCode: runCode,
        dataset: dataset,
        strategy: effectiveStrategy,
      );

      _runs.insert(0, simulated.run);
      _tradesByRunId[simulated.run.id!.uuid] = simulated.trades;
      _activeRunId = simulated.run.id;
      _statusMessage =
          'Executed $runCode on ${dataset.symbol} (${simulated.trades.length} trades)';
      return simulated.run;
    } finally {
      _isRunningBacktest = false;
      notifyListeners();
    }
  }

  @override
  Future<void> loadBacktestRun(BacktestRun run) async {
    _activeRunId = run.id;
    if (_findDataset(run.datasetId) != null) {
      _selectedDatasetId = run.datasetId;
    }
    if (_findStrategy(run.strategyId) != null) {
      _selectedStrategyId = run.strategyId;
    }
    _activeTab = QuantWorkspaceTab.studio;
    _statusMessage = 'Loaded ${run.runCode} into Backtest Studio';
    notifyListeners();
  }

  @override
  String buildTradesCsvExport() {
    return CsvBacktestEngine.formatTradesCsv(
      runCode: activeRun?.runCode ?? 'BT-000',
      trades: activeTrades,
    );
  }

  String _dedupeDatasetName(String base) {
    final normalized = base.isEmpty ? 'Imported Dataset' : base;
    if (!_datasets.any((d) => d.name == normalized)) return normalized;
    var suffix = 2;
    while (_datasets.any((d) => d.name == '$normalized ($suffix)')) {
      suffix++;
    }
    return '$normalized ($suffix)';
  }

  String _dedupeStrategyName(String base) {
    final normalized = base.isEmpty ? 'Custom Strategy' : base;
    if (!_strategies.any((s) => s.name == normalized)) return normalized;
    var suffix = 2;
    while (_strategies.any((s) => s.name == '$normalized ($suffix)')) {
      suffix++;
    }
    return '$normalized ($suffix)';
  }

  void _seedInitialWorkspace() {
    final now = DateTime.now().toUtc();

    final niftyCsv = QuantEngine.generateNifty120Csv();
    final opsCsv = QuantEngine.generateOperational90Csv();

    final niftyPreview = parseCsvPreview(niftyCsv);
    final opsPreview = parseCsvPreview(opsCsv);

    final niftyDataset = CsvDataset(
      id: _uuid.v7obj(),
      name: 'NIFTY50 Daily (120 Sessions)',
      symbol: 'NIFTY50',
      datasetType: 'market_ohlcv',
      rowCount: niftyPreview.rowCount,
      dateRangeStart: niftyPreview.dateRangeStart,
      dateRangeEnd: niftyPreview.dateRangeEnd,
      columnsJson: jsonEncode(niftyPreview.headers),
      rawCsvContent: niftyCsv,
      createdAt: now,
      updatedAt: now,
    );

    final opsDataset = CsvDataset(
      id: _uuid.v7obj(),
      name: 'Server Latency & Cost Index (90 Days)',
      symbol: 'OPS-LATENCY',
      datasetType: 'operational_series',
      rowCount: opsPreview.rowCount,
      dateRangeStart: opsPreview.dateRangeStart,
      dateRangeEnd: opsPreview.dateRangeEnd,
      columnsJson: jsonEncode(opsPreview.headers),
      rawCsvContent: opsCsv,
      createdAt: now,
      updatedAt: now,
    );

    _datasets.addAll(<CsvDataset>[niftyDataset, opsDataset]);

    final smaStrategy = StrategyRule(
      id: _uuid.v7obj(),
      name: 'SMA 5/20 Momentum',
      ruleType: StrategyRuleType.smaCrossover.id,
      paramsJson: jsonEncode(<String, dynamic>{
        'fastPeriod': 5,
        'slowPeriod': 20,
        'stopLossPct': 3.0,
        'takeProfitPct': 8.0,
        'feeBps': 10,
      }),
      initialCapital: 100000.0,
      positionSizePct: 100.0,
      description: 'Dual moving average trend follower with hard risk bands.',
      updatedAt: now,
    );

    final rsiStrategy = StrategyRule(
      id: _uuid.v7obj(),
      name: 'RSI-14 Mean Reversion',
      ruleType: StrategyRuleType.rsiMeanReversion.id,
      paramsJson: jsonEncode(<String, dynamic>{
        'fastPeriod': 14,
        'slowPeriod': 30,
        'oversold': 32,
        'overbought': 68,
        'stopLossPct': 3.5,
        'takeProfitPct': 7.5,
        'feeBps': 10,
      }),
      initialCapital: 100000.0,
      positionSizePct: 100.0,
      description: 'Wilder RSI-14 oversold rebound & overbought exit.',
      updatedAt: now,
    );

    final breakoutStrategy = StrategyRule(
      id: _uuid.v7obj(),
      name: '20-Day Channel Breakout',
      ruleType: StrategyRuleType.breakoutChannel.id,
      paramsJson: jsonEncode(<String, dynamic>{
        'fastPeriod': 8,
        'slowPeriod': 20,
        'stopLossPct': 4.0,
        'takeProfitPct': 11.0,
        'feeBps': 12,
      }),
      initialCapital: 100000.0,
      positionSizePct: 100.0,
      description: 'Channel breakout entering above 20-day rolling high.',
      updatedAt: now,
    );

    _strategies.addAll(<StrategyRule>[
      smaStrategy,
      rsiStrategy,
      breakoutStrategy,
    ]);

    _selectedDatasetId = niftyDataset.id;
    _selectedStrategyId = smaStrategy.id;

    for (final pair in <(CsvDataset, StrategyRule)>[
      (opsDataset, breakoutStrategy),
      (niftyDataset, smaStrategy),
    ]) {
      final runCode = 'BT-${_runSequence.toString().padLeft(3, '0')}';
      _runSequence++;
      final result = CsvBacktestEngine.simulate(
        runId: _uuid.v7obj(),
        runCode: runCode,
        dataset: pair.$1,
        strategy: pair.$2,
      );
      _runs.insert(0, result.run);
      _tradesByRunId[result.run.id!.uuid] = result.trades;
      _activeRunId = result.run.id;
    }

    _statusMessage = 'Offline Engine Ready';
  }
}
