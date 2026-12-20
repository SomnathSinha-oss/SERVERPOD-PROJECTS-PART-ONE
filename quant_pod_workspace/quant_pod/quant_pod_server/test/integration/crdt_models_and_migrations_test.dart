import 'dart:convert';
import 'dart:io';

import 'package:quant_pod_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  group('CRDT Models Protocol Serialization', () {
    test('CsvDataset round-trips through JSON serialization', () {
      final now = DateTime.utc(2025, 4, 1);
      final dataset = CsvDataset(
        id: const Uuid().v7obj(),
        name: 'NIFTY50 Daily',
        symbol: 'NIFTY50',
        datasetType: 'market_ohlcv',
        rowCount: 120,
        dateRangeStart: '2025-01-02',
        dateRangeEnd: '2025-06-18',
        columnsJson: jsonEncode(<String>['date', 'close']),
        rawCsvContent: 'date,close\n2025-01-02,23420.0',
        createdAt: now,
        updatedAt: now,
      );

      final decoded = CsvDataset.fromJson(dataset.toJsonForProtocol());
      expect(decoded.id, dataset.id);
      expect(decoded.name, 'NIFTY50 Daily');
      expect(decoded.symbol, 'NIFTY50');
      expect(decoded.rowCount, 120);
    });

    test(
      'StrategyRule, BacktestRun, and SimulatedTrade round-trip cleanly',
      () {
        final now = DateTime.utc(2025, 4, 1);
        final datasetId = const Uuid().v7obj();
        final strategyId = const Uuid().v7obj();
        final runId = const Uuid().v7obj();

        final strategy = StrategyRule(
          id: strategyId,
          name: 'SMA 5/20',
          ruleType: 'sma_crossover',
          paramsJson: '{"fastPeriod":5,"slowPeriod":20}',
          updatedAt: now,
        );
        final run = BacktestRun(
          id: runId,
          datasetId: datasetId,
          strategyId: strategyId,
          runCode: 'BT-001',
          initialCapital: 100000.0,
          finalEquity: 112500.0,
          totalReturnPct: 12.5,
          maxDrawdownPct: 4.2,
          sharpeRatio: 1.45,
          winRatePct: 60.0,
          totalTrades: 5,
          equityCurveJson: '[]',
          executedAt: now,
        );
        final trade = SimulatedTrade(
          id: const Uuid().v7obj(),
          runId: runId,
          entryDate: '2025-01-05',
          exitDate: '2025-01-12',
          side: 'long',
          entryPrice: 100.0,
          exitPrice: 112.5,
          quantity: 10.0,
          pnlAmount: 125.0,
          pnlPct: 12.5,
          exitReason: 'take_profit',
        );

        final decodedStrategy = StrategyRule.fromJson(
          strategy.toJsonForProtocol(),
        );
        final decodedRun = BacktestRun.fromJson(run.toJsonForProtocol());
        final decodedTrade = SimulatedTrade.fromJson(trade.toJsonForProtocol());

        expect(decodedStrategy.initialCapital, 100000.0);
        expect(decodedStrategy.positionSizePct, 100.0);
        expect(decodedRun.runCode, 'BT-001');
        expect(decodedRun.sharpeRatio, 1.45);
        expect(decodedTrade.exitReason, 'take_profit');
      },
    );
  });

  group('Migration Integrity', () {
    test('latest migration contains all 4 CRDT tables and deferred FKs', () {
      final registry = File('migrations/migration_registry.txt');
      expect(registry.existsSync(), isTrue);

      final versions = registry
          .readAsLinesSync()
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList(growable: false);
      expect(versions, isNotEmpty);

      final latestVersion = versions.last;
      final definitionSql = File(
        'migrations/$latestVersion/definition.sql',
      ).readAsStringSync();

      for (final table in <String>[
        'csv_datasets',
        'strategy_rules',
        'backtest_runs',
        'simulated_trades',
        'offline_sync_spaces',
        'crdt_data_rows',
      ]) {
        expect(
          definitionSql,
          contains('CREATE TABLE "$table"'),
          reason: 'Missing table $table in $latestVersion/definition.sql',
        );
      }

      expect(definitionSql, contains('ON DELETE CASCADE'));
      expect(definitionSql, contains('DEFERRABLE INITIALLY DEFERRED'));
    });
  });

  withServerpod('Given synced CRDT tables in database', (
    sessionBuilder,
    endpoints,
  ) {
    test(
      'inserts inside transactionForUser and cascades deletes across relations',
      () async {
        final session = sessionBuilder.build();
        final crdtSession = OfflineSyncDatabaseSession.wraps(
          session,
          syncTables: syncTables,
        );
        await crdtSession.db.initialize();
        final userId = const Uuid().v4obj();
        final now = DateTime.now().toUtc();

        await crdtSession.db.transactionForUser(userId, (tx) async {
          final dataset = await CsvDataset.db.insertRow(
            crdtSession,
            CsvDataset(
              name: 'Test Dataset',
              symbol: 'TEST',
              datasetType: 'market_ohlcv',
              rowCount: 2,
              dateRangeStart: '2025-01-01',
              dateRangeEnd: '2025-01-02',
              columnsJson: '["date","close"]',
              rawCsvContent: 'date,close\n2025-01-01,100\n2025-01-02,105',
              createdAt: now,
              updatedAt: now,
            ),
            transaction: tx,
          );

          final strategy = await StrategyRule.db.insertRow(
            crdtSession,
            StrategyRule(
              name: 'Test Rule',
              ruleType: 'sma_crossover',
              paramsJson: '{"fastPeriod":5,"slowPeriod":20}',
              updatedAt: now,
            ),
            transaction: tx,
          );

          final run = await BacktestRun.db.insertRow(
            crdtSession,
            BacktestRun(
              datasetId: dataset.id!,
              strategyId: strategy.id!,
              runCode: 'BT-TEST-001',
              initialCapital: 100000,
              finalEquity: 105000,
              totalReturnPct: 5.0,
              maxDrawdownPct: 1.0,
              sharpeRatio: 1.2,
              winRatePct: 100.0,
              totalTrades: 1,
              equityCurveJson: '[]',
              executedAt: now,
            ),
            transaction: tx,
          );

          await SimulatedTrade.db.insertRow(
            crdtSession,
            SimulatedTrade(
              runId: run.id!,
              entryDate: '2025-01-01',
              exitDate: '2025-01-02',
              side: 'long',
              entryPrice: 100,
              exitPrice: 105,
              quantity: 1000,
              pnlAmount: 5000,
              pnlPct: 5.0,
              exitReason: 'end_of_data',
            ),
            transaction: tx,
          );

          // Deleting parent dataset must cascade to BacktestRun and SimulatedTrade.
          await CsvDataset.db.deleteRow(crdtSession, dataset, transaction: tx);

          final remainingRuns = await BacktestRun.db.find(
            crdtSession,
            where: (t) => t.id.equals(run.id!),
            transaction: tx,
          );
          final remainingTrades = await SimulatedTrade.db.find(
            crdtSession,
            where: (t) => t.runId.equals(run.id!),
            transaction: tx,
          );
          expect(remainingRuns, isEmpty);
          expect(remainingTrades, isEmpty);
        });
      },
    );
  });
}
