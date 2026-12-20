import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode, kIsWeb;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:quant_pod_client/quant_pod_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_database/serverpod_database.dart';
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart';

import '../controllers/quant_pod_controller.dart';
import 'quant_engine.dart';

/// Local-first SQLite CRDT session manager and Serverpod sync controller.
///
/// All reads and writes execute against the local SQLite database opened via
/// `client.createSyncSession(...)` so QuantPod works 100% offline first, then
/// replicates via `client.offlineSync.syncOnce` + `syncContinuously` once
/// authenticated against the Serverpod backend.
class QuantSyncService extends QuantPodController {
  QuantSyncService({required this.client});

  static const Uuid _uuid = Uuid();

  /// Deterministic offline user ID used before the user signs in with Email OTP.
  static final UuidValue _offlineGuestUserId = UuidValue.fromString(
    '00000000-0000-4000-8000-000000000001',
  );

  final Client client;

  OfflineSyncDatabaseSession? _session;
  OfflineSyncSubscription? _syncSubscription;
  StreamSubscription<List<CsvDataset>>? _datasetsWatchSub;
  StreamSubscription<List<StrategyRule>>? _strategiesWatchSub;
  StreamSubscription<List<BacktestRun>>? _runsWatchSub;
  bool _authListenerAttached = false;
  UuidValue? _activeUserId;
  bool _disposed = false;

  QuantWorkspaceTab _activeTab = QuantWorkspaceTab.studio;
  SyncConnectionStatus _syncStatus = SyncConnectionStatus.offline;
  String? _statusMessage = 'Initializing local SQLite CRDT vault...';
  String? _syncError;
  bool _isRunningBacktest = false;

  List<CsvDataset> _datasets = <CsvDataset>[];
  List<StrategyRule> _strategies = <StrategyRule>[];
  List<BacktestRun> _runs = <BacktestRun>[];
  List<SimulatedTrade> _activeTrades = <SimulatedTrade>[];

  UuidValue? _selectedDatasetId;
  UuidValue? _selectedStrategyId;
  UuidValue? _activeRunId;

  @override
  QuantWorkspaceTab get activeTab => _activeTab;

  @override
  SyncConnectionStatus get syncStatus => _syncStatus;

  @override
  String? get statusMessage => _statusMessage;

  @override
  String? get syncError => _syncError;

  @override
  bool get isRunningBacktest => _isRunningBacktest;

  @override
  bool get isAuthenticated => client.auth.isAuthenticated;

  @override
  List<CsvDataset> get datasets => List<CsvDataset>.unmodifiable(_datasets);

  @override
  List<StrategyRule> get strategies =>
      List<StrategyRule>.unmodifiable(_strategies);

  @override
  List<BacktestRun> get runs => List<BacktestRun>.unmodifiable(_runs);

  @override
  List<SimulatedTrade> get activeTrades =>
      List<SimulatedTrade>.unmodifiable(_activeTrades);

  @override
  CsvDataset? get selectedDataset => _findDataset(_selectedDatasetId);

  @override
  StrategyRule? get selectedStrategy => _findStrategy(_selectedStrategyId);

  @override
  BacktestRun? get activeRun => _findRun(_activeRunId);

  @override
  List<EquityPoint> get activeEquityCurve {
    final run = activeRun;
    if (run == null) return const <EquityPoint>[];
    return EquityCurvePoint.decodeList(run.equityCurveJson);
  }

  /// Opens the local SQLite CRDT session, seeds first-run demo data if empty,
  /// binds live `.watch()` queries, and starts sync if already authenticated.
  Future<void> initialize() async {
    if (!_authListenerAttached) {
      client.auth.authInfoListenable.addListener(_onAuthChanged);
      _authListenerAttached = true;
    }

    final targetUserId =
        client.auth.authInfo?.authUserId ?? _offlineGuestUserId;
    await _openSessionForUser(targetUserId);

    if (client.auth.isAuthenticated) {
      unawaited(retrySync());
    }
  }

  void _onAuthChanged() {
    if (_disposed) return;
    final nextUserId = client.auth.authInfo?.authUserId ?? _offlineGuestUserId;
    if (nextUserId != _activeUserId) {
      unawaited(_switchUserSession(nextUserId));
    } else {
      notifyListeners();
    }
  }

  Future<void> _switchUserSession(UuidValue userId) async {
    await _openSessionForUser(userId);
    if (client.auth.isAuthenticated) {
      await retrySync();
    } else {
      _syncStatus = SyncConnectionStatus.offline;
      _statusMessage = 'Offline local CRDT vault active';
      notifyListeners();
    }
  }

  Future<void> _openSessionForUser(UuidValue userId) async {
    await _closeCurrentSession();
    _activeUserId = userId;

    final dbFileName = userId == _offlineGuestUserId
        ? 'quant_pod_offline.db'
        : 'quant_pod_${userId.uuid}.db';
    final dbPath = await _resolveDatabasePath(dbFileName);

    final session = await client.createSyncSession(
      dbPath,
      isDebugMode: kDebugMode,
      persistentUserId: userId,
    );
    _session = session;

    await _seedDemoWorkspaceIfEmpty(session, userId);
    await _refreshAllFromDatabase(session);
    _attachWatchStreams(session);

    _statusMessage = client.auth.isAuthenticated
        ? 'SQLite CRDT vault ready • Connecting sync...'
        : 'Offline SQLite CRDT vault ready (${_datasets.length} datasets)';
    notifyListeners();
  }

  Future<String> _resolveDatabasePath(String fileName) async {
    if (kIsWeb) return fileName;
    final dir = await getApplicationSupportDirectory();
    return p.join(dir.path, fileName);
  }

  Future<void> _closeCurrentSession() async {
    await _syncSubscription?.cancel();
    _syncSubscription = null;

    await _datasetsWatchSub?.cancel();
    _datasetsWatchSub = null;
    await _strategiesWatchSub?.cancel();
    _strategiesWatchSub = null;
    await _runsWatchSub?.cancel();
    _runsWatchSub = null;

    final current = _session;
    _session = null;
    if (current != null) {
      await current.close();
    }
  }

  void _attachWatchStreams(OfflineSyncDatabaseSession session) {
    _datasetsWatchSub = CsvDataset.db
        .watch(
          session,
          orderBy: (t) => t.updatedAt.desc(),
        )
        .listen((rows) {
          _datasets = rows;
          if (_selectedDatasetId == null ||
              !rows.any((d) => d.id == _selectedDatasetId)) {
            _selectedDatasetId = rows.isNotEmpty ? rows.first.id : null;
          }
          notifyListeners();
        });

    _strategiesWatchSub = StrategyRule.db
        .watch(
          session,
          orderBy: (t) => t.updatedAt.desc(),
        )
        .listen((rows) {
          _strategies = rows;
          if (_selectedStrategyId == null ||
              !rows.any((s) => s.id == _selectedStrategyId)) {
            _selectedStrategyId = rows.isNotEmpty ? rows.first.id : null;
          }
          notifyListeners();
        });

    _runsWatchSub = BacktestRun.db
        .watch(
          session,
          orderBy: (t) => t.executedAt.desc(),
        )
        .listen((rows) {
          _runs = rows;
          if (_activeRunId == null || !rows.any((r) => r.id == _activeRunId)) {
            _activeRunId = rows.isNotEmpty ? rows.first.id : null;
            unawaited(_loadActiveTradesFromDb());
          }
          notifyListeners();
        });
  }

  Future<void> _refreshAllFromDatabase(
    OfflineSyncDatabaseSession session,
  ) async {
    final loadedDatasets = await CsvDataset.db.find(
      session,
      orderBy: (t) => t.updatedAt.desc(),
    );
    final loadedStrategies = await StrategyRule.db.find(
      session,
      orderBy: (t) => t.updatedAt.desc(),
    );
    final loadedRuns = await BacktestRun.db.find(
      session,
      orderBy: (t) => t.executedAt.desc(),
    );

    _datasets = loadedDatasets;
    _strategies = loadedStrategies;
    _runs = loadedRuns;

    if (_selectedDatasetId == null ||
        !_datasets.any((d) => d.id == _selectedDatasetId)) {
      _selectedDatasetId = _datasets.isNotEmpty ? _datasets.first.id : null;
    }
    if (_selectedStrategyId == null ||
        !_strategies.any((s) => s.id == _selectedStrategyId)) {
      _selectedStrategyId = _strategies.isNotEmpty
          ? _strategies.first.id
          : null;
    }
    if (_activeRunId == null || !_runs.any((r) => r.id == _activeRunId)) {
      _activeRunId = _runs.isNotEmpty ? _runs.first.id : null;
    }

    await _loadActiveTradesFromDb();
  }

  Future<void> _loadActiveTradesFromDb() async {
    final session = _session;
    final run = activeRun;
    if (session == null || run?.id == null) {
      _activeTrades = <SimulatedTrade>[];
      return;
    }
    _activeTrades = await SimulatedTrade.db.find(
      session,
      where: (t) => t.runId.equals(run!.id!),
      orderBy: (t) => t.entryDate,
    );
    notifyListeners();
  }

  Future<void> _seedDemoWorkspaceIfEmpty(
    OfflineSyncDatabaseSession session,
    UuidValue userId,
  ) async {
    final existingDatasets = await CsvDataset.db.find(session, limit: 1);
    final existingStrategies = await StrategyRule.db.find(session, limit: 1);
    if (existingDatasets.isNotEmpty || existingStrategies.isNotEmpty) {
      return;
    }

    final now = DateTime.now().toUtc();
    final niftyCsv = QuantEngine.generateNifty120Csv();
    final opsCsv = QuantEngine.generateOperational90Csv();

    final niftyDoc = QuantEngine.parseCsvDocument(niftyCsv);
    final opsDoc = QuantEngine.parseCsvDocument(opsCsv);

    // Deterministic UUIDv5 IDs prevent duplicate-row conflicts if seeded offline
    // across multiple devices before first CRDT sync.
    final niftyDataset = CsvDataset(
      id: _uuid.v5obj(userId.uuid, 'seed:dataset:nifty50-120'),
      name: 'NIFTY50 Daily (120 Sessions)',
      symbol: 'NIFTY50',
      datasetType: 'market_ohlcv',
      rowCount: niftyDoc.series.length,
      dateRangeStart: niftyDoc.dateRangeStart,
      dateRangeEnd: niftyDoc.dateRangeEnd,
      columnsJson: jsonEncode(niftyDoc.headers),
      rawCsvContent: niftyCsv,
      createdAt: now,
      updatedAt: now,
    );

    final opsDataset = CsvDataset(
      id: _uuid.v5obj(userId.uuid, 'seed:dataset:ops-latency-90'),
      name: 'Server Latency & Cost Index (90 Days)',
      symbol: 'OPS-LATENCY',
      datasetType: 'operational_series',
      rowCount: opsDoc.series.length,
      dateRangeStart: opsDoc.dateRangeStart,
      dateRangeEnd: opsDoc.dateRangeEnd,
      columnsJson: jsonEncode(opsDoc.headers),
      rawCsvContent: opsCsv,
      createdAt: now.subtract(const Duration(minutes: 1)),
      updatedAt: now.subtract(const Duration(minutes: 1)),
    );

    final smaStrategy = StrategyRule(
      id: _uuid.v5obj(userId.uuid, 'seed:strategy:sma-5-20'),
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
      description: '5-bar / 20-bar moving average crossover with risk bands.',
      updatedAt: now,
    );

    final rsiStrategy = StrategyRule(
      id: _uuid.v5obj(userId.uuid, 'seed:strategy:rsi-14'),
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
      updatedAt: now.subtract(const Duration(minutes: 1)),
    );

    final breakoutStrategy = StrategyRule(
      id: _uuid.v5obj(userId.uuid, 'seed:strategy:breakout-20'),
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
      description: 'Donchian breakout above 20-day rolling high.',
      updatedAt: now.subtract(const Duration(minutes: 2)),
    );

    final bt1Id = _uuid.v5obj(userId.uuid, 'seed:run:bt-001');
    final bt2Id = _uuid.v5obj(userId.uuid, 'seed:run:bt-002');

    final bt1 = QuantEngine.runBacktest(
      series: niftyDoc.series,
      strategy: smaStrategy,
      datasetId: niftyDataset.id,
      runId: bt1Id,
      runCode: 'BT-001',
    );
    final bt2 = QuantEngine.runBacktest(
      series: opsDoc.series,
      strategy: breakoutStrategy,
      datasetId: opsDataset.id,
      runId: bt2Id,
      runCode: 'BT-002',
    );

    await session.db.transaction((tx) async {
      await CsvDataset.db.insert(
        session,
        <CsvDataset>[niftyDataset, opsDataset],
        transaction: tx,
        ignoreConflicts: true,
      );
      await StrategyRule.db.insert(
        session,
        <StrategyRule>[smaStrategy, rsiStrategy, breakoutStrategy],
        transaction: tx,
        ignoreConflicts: true,
      );
      await BacktestRun.db.insert(
        session,
        <BacktestRun>[bt1.run, bt2.run],
        transaction: tx,
        ignoreConflicts: true,
      );

      final allTrades = <SimulatedTrade>[...bt1.trades, ...bt2.trades];
      if (allTrades.isNotEmpty) {
        await SimulatedTrade.db.insert(
          session,
          allTrades,
          transaction: tx,
          ignoreConflicts: true,
        );
      }
    });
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
    final session = _session;
    if (session == null) return;
    if (!client.auth.isAuthenticated) {
      _syncStatus = SyncConnectionStatus.offline;
      _statusMessage = 'Sign in with Email OTP to enable CRDT cloud sync';
      notifyListeners();
      return;
    }
    if (_syncStatus == SyncConnectionStatus.syncing) return;

    _syncStatus = SyncConnectionStatus.syncing;
    _syncError = null;
    _statusMessage = 'Running initial CRDT sync with Serverpod...';
    notifyListeners();

    try {
      await _syncSubscription?.cancel();
      _syncSubscription = null;

      await client.offlineSync.syncOnce(
        session,
        onMergeSuccess: _handleMergeSuccess,
      );

      final subscription = client.offlineSync.syncContinuously(
        session,
        onMergeSuccess: _handleMergeSuccess,
      );
      _syncSubscription = subscription;

      unawaited(
        subscription.done.then(
          (_) {
            if (_disposed || _syncSubscription != subscription) return;
            _syncStatus = SyncConnectionStatus.offline;
            _statusMessage = 'CRDT sync stream closed • Click pill to retry';
            notifyListeners();
          },
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('[QuantPod Sync] Continuous sync error: $error');
            debugPrint('$stackTrace');
            if (_disposed || _syncSubscription != subscription) return;
            _syncStatus = SyncConnectionStatus.offline;
            _syncError = '$error';
            _statusMessage = 'Sync interrupted: $error';
            notifyListeners();
          },
        ),
      );

      _syncStatus = SyncConnectionStatus.synced;
      _statusMessage = 'Synced via Serverpod CRDT continuous stream';
      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('[QuantPod Sync] syncOnce failed: $error');
      debugPrint('$stackTrace');
      _syncStatus = SyncConnectionStatus.offline;
      _syncError = '$error';
      _statusMessage = 'Offline (Server unreachable: $error)';
      notifyListeners();
    }
  }

  void _handleMergeSuccess(OfflineSyncMergeEvent event) {
    switch (event) {
      case OfflineSyncReceivedMerge(:final affectedTables):
        debugPrint(
          '[QuantPod Sync] Received merge for ${event.spaceUuid} tables=$affectedTables',
        );
        if (affectedTables.contains('simulated_trades')) {
          unawaited(_loadActiveTradesFromDb());
        }
      case OfflineSyncSentMerge():
        debugPrint(
          '[QuantPod Sync] Sent merge acked for ${event.spaceUuid} hlc=${event.batchHlc}',
        );
    }
  }

  @override
  Future<void> signOut() async {
    await _syncSubscription?.cancel();
    _syncSubscription = null;
    await client.auth.signOutDevice();
    _syncStatus = SyncConnectionStatus.offline;
    _statusMessage = 'Signed out • Offline local SQLite mode';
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
    final session = _session;
    if (session == null) {
      throw StateError('Local SQLite session is not initialized.');
    }

    final doc = QuantEngine.parseCsvDocument(rawCsvContent);
    if (!doc.isValid) {
      throw FormatException(doc.error ?? 'Invalid CSV payload.');
    }

    final now = DateTime.now().toUtc();
    final uniqueName = _dedupeDatasetName(name.trim());
    final draft = CsvDataset(
      id: _uuid.v7obj(),
      name: uniqueName,
      symbol: symbol.trim().isEmpty ? 'CUSTOM' : symbol.trim().toUpperCase(),
      datasetType: datasetType,
      rowCount: doc.series.length,
      dateRangeStart: doc.dateRangeStart,
      dateRangeEnd: doc.dateRangeEnd,
      columnsJson: jsonEncode(doc.headers),
      rawCsvContent: rawCsvContent.trim(),
      createdAt: now,
      updatedAt: now,
    );

    // Optimistic UI update before SQLite commit finishes.
    _datasets = <CsvDataset>[draft, ..._datasets];
    _selectedDatasetId = draft.id;
    _statusMessage = 'Saved ${draft.symbol} (${draft.rowCount} rows) locally';
    notifyListeners();

    final inserted = await CsvDataset.db.insertRow(session, draft);
    _datasets = _datasets
        .map((item) => item.id == draft.id ? inserted : item)
        .toList(growable: false);
    _selectedDatasetId = inserted.id;
    notifyListeners();
    return inserted;
  }

  @override
  Future<void> deleteDataset(CsvDataset dataset) async {
    final session = _session;
    if (session == null) return;

    _datasets = _datasets
        .where((item) => item.id != dataset.id)
        .toList(growable: false);
    if (_selectedDatasetId == dataset.id) {
      _selectedDatasetId = _datasets.isNotEmpty ? _datasets.first.id : null;
    }
    notifyListeners();

    await CsvDataset.db.deleteRow(session, dataset);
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
    final session = _session;
    if (session == null) {
      throw StateError('Local SQLite session is not initialized.');
    }

    final now = DateTime.now().toUtc();
    final normalizedDesc = (description?.trim().isEmpty ?? true)
        ? null
        : description!.trim();

    if (existingId != null) {
      final existing = _findStrategy(existingId);
      if (existing != null) {
        final updatedDraft = existing.copyWith(
          name: name.trim(),
          ruleType: ruleType,
          paramsJson: jsonEncode(params),
          initialCapital: initialCapital,
          positionSizePct: positionSizePct,
          description: normalizedDesc,
          updatedAt: now,
        );

        _strategies = _strategies
            .map((s) => s.id == existingId ? updatedDraft : s)
            .toList(growable: false);
        _selectedStrategyId = updatedDraft.id;
        _statusMessage = 'Updated strategy ${updatedDraft.name}';
        notifyListeners();

        return await StrategyRule.db.updateRow(
          session,
          updatedDraft,
          columns: (t) => [
            t.name,
            t.ruleType,
            t.paramsJson,
            t.initialCapital,
            t.positionSizePct,
            t.description,
            t.updatedAt,
          ],
        );
      }
    }

    final createdDraft = StrategyRule(
      id: _uuid.v7obj(),
      name: _dedupeStrategyName(name.trim()),
      ruleType: ruleType,
      paramsJson: jsonEncode(params),
      initialCapital: initialCapital,
      positionSizePct: positionSizePct,
      description: normalizedDesc,
      updatedAt: now,
    );

    _strategies = <StrategyRule>[createdDraft, ..._strategies];
    _selectedStrategyId = createdDraft.id;
    _statusMessage = 'Created strategy ${createdDraft.name}';
    notifyListeners();

    return await StrategyRule.db.insertRow(session, createdDraft);
  }

  @override
  Future<void> updateActiveStrategyParameters({
    required Map<String, dynamic> params,
    required double initialCapital,
  }) async {
    final session = _session;
    final current = selectedStrategy;
    if (session == null || current?.id == null) return;

    final now = DateTime.now().toUtc();
    final encodedParams = jsonEncode(params);
    final updated = current!.copyWith(
      paramsJson: encodedParams,
      initialCapital: initialCapital,
      updatedAt: now,
    );

    _strategies = _strategies
        .map((s) => s.id == current.id ? updated : s)
        .toList(growable: false);
    notifyListeners();

    await StrategyRule.db.updateById(
      session,
      current.id!,
      columnValues: (t) => [
        t.paramsJson(encodedParams),
        t.initialCapital(initialCapital),
        t.updatedAt(now),
      ],
    );
  }

  @override
  Future<BacktestRun?> runBacktest({
    Map<String, dynamic>? overrideParams,
    double? overrideInitialCapital,
  }) async {
    final session = _session;
    final dataset = selectedDataset;
    final strategy = selectedStrategy;
    if (session == null || dataset == null || strategy == null) return null;

    _isRunningBacktest = true;
    notifyListeners();

    try {
      var effectiveStrategy = strategy;
      if (overrideParams != null || overrideInitialCapital != null) {
        final now = DateTime.now().toUtc();
        final encodedParams = overrideParams != null
            ? jsonEncode(overrideParams)
            : strategy.paramsJson;
        final cap = overrideInitialCapital ?? strategy.initialCapital;
        effectiveStrategy = strategy.copyWith(
          paramsJson: encodedParams,
          initialCapital: cap,
          updatedAt: now,
        );
        _strategies = _strategies
            .map((s) => s.id == strategy.id ? effectiveStrategy : s)
            .toList(growable: false);

        if (strategy.id != null) {
          await StrategyRule.db.updateById(
            session,
            strategy.id!,
            columnValues: (t) => [
              t.paramsJson(encodedParams),
              t.initialCapital(cap),
              t.updatedAt(now),
            ],
          );
        }
      }

      final series = QuantEngine.parseCsvRows(dataset.rawCsvContent);
      final runCode = _nextRunCode();
      final result = QuantEngine.runBacktest(
        series: series,
        strategy: effectiveStrategy,
        datasetId: dataset.id,
        runId: _uuid.v7obj(),
        runCode: runCode,
      );

      // Optimistic update before SQLite commit finishes.
      _runs = <BacktestRun>[result.run, ..._runs];
      _activeRunId = result.run.id;
      _activeTrades = result.trades;
      _statusMessage =
          'Executed $runCode on ${dataset.symbol} (${result.trades.length} trades)';
      notifyListeners();

      await session.db.transaction((tx) async {
        await BacktestRun.db.insertRow(
          session,
          result.run,
          transaction: tx,
        );
        if (result.trades.isNotEmpty) {
          await SimulatedTrade.db.insert(
            session,
            result.trades,
            transaction: tx,
          );
        }
      });

      return result.run;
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

    await _loadActiveTradesFromDb();
  }

  @override
  String buildTradesCsvExport() {
    return CsvBacktestEngine.formatTradesCsv(
      runCode: activeRun?.runCode ?? 'BT-000',
      trades: activeTrades,
    );
  }

  String _nextRunCode() {
    var maxNum = 0;
    final regex = RegExp(r'^BT-(\d+)$');
    for (final run in _runs) {
      final match = regex.firstMatch(run.runCode);
      if (match != null) {
        final numVal = int.tryParse(match.group(1)!) ?? 0;
        if (numVal > maxNum) maxNum = numVal;
      }
    }
    return 'BT-${(maxNum + 1).toString().padLeft(3, '0')}';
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

  @override
  void dispose() {
    _disposed = true;
    if (_authListenerAttached) {
      client.auth.authInfoListenable.removeListener(_onAuthChanged);
    }
    unawaited(_closeCurrentSession());
    super.dispose();
  }
}
