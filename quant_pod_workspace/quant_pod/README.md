# QuantPod — Local-First Offline CSV Strategy Backtester

**QuantPod** is an offline-first quantitative & operational CSV strategy backtester built with **Flutter Web**, **Serverpod 4.2**, and **SQLite WASM + CRDT Offline Sync**. Upload historical market OHLCV or operational time-series CSV datasets locally, iterate on custom pure-Dart trading/trigger rules in milliseconds without network round-trips, inspect interactive equity curves and underwater drawdowns, export UTF-8 BOM trade logs, and synchronize state across devices via Serverpod's CRDT replication engine.

---

## Key Capabilities

- **Local-First Offline Execution (`Local SQLite <-> Serverpod 4.2 CRDT <-> PostgreSQL`)**
  - Every CSV upload, strategy rule edit, backtest execution, and simulated trade ledger writes directly to the browser's local SQLite WASM database (`sqlite3.wasm` + `db_worker.js`) via `client.createSyncSession(...)` and reactive `.watch(...)` streams.
  - Changes persist across browser reloads (`F5`) and automatically replicate via `client.offlineSync.syncOnce` and `syncContinuously` when signed in with Serverpod Email OTP authentication.
- **Offline CSV Ingestion & Inspection**
  - Browser file picker (`package:web` `FileReader`) and direct paste-CSV modal (`Ctrl+U`) with automatic header detection (`date`/`timestamp` + `close`/`value` + optional `open`, `high`, `low`, `volume`), whitespace trimming, malformed-row skipping, and a 15-row schema inspector.
- **Pure-Dart Quantitative Simulation Engine (`QuantEngine`)**
  - **Technical Indicators:** Simple Moving Average (`computeSma`), Wilder-smoothed Relative Strength Index (`computeRsi`), and N-bar rolling high/low envelopes (`computeRollingHighLow`).
  - **4 Deterministic Strategy Rule Engines:**
    1. `sma_crossover` — Fast SMA crossing above/below Slow SMA.
    2. `rsi_mean_reversion` — Oversold RSI entry, overbought RSI exit.
    3. `breakout_channel` — Close breaking above rolling N-bar high / below fast N-bar low.
    4. `threshold_trigger` — Operational or price series crossing configurable upper/lower thresholds or moving-baseline triggers.
  - **Risk & Fee Modeling:** Configurable `stopLossPct`, `takeProfitPct`, `positionSizePct`, `initialCapital`, and round-trip `feeBps`, producing `finalEquity`, `totalReturnPct`, `maxDrawdownPct`, annualized `sharpeRatio` (zero-variance safe), `winRatePct`, `totalTrades`, and a Buy & Hold benchmark overlay.
- **High-Contrast Dark Quantitative Terminal UI**
  - Custom obsidian/charcoal terminal palette (`#0B0E14`, `#121722`, `#181F2E`) with tabular monospace typography (`FontFeature.tabularFigures()`).
  - Dual-pane `CustomPainter` **Equity Curve & Underwater Drawdown Chart** with interactive hover crosshairs and tooltips.
  - Inline **Live Parameter Tuning Strip**, sortable **Simulated Trade Ledger**, **Run History & Strategy Comparison** (`BT-001`, `BT-002`...), keyboard shortcuts (`R` to run, `Ctrl+U` to upload CSV, `Esc` to close modals), and one-click **UTF-8 BOM CSV Export** for Excel compatibility.

---

## Architecture & Sync Flow

```text
+-------------------------------------------------------------------+
|                     Flutter Web (quant_pod_flutter)               |
|  QuantShell  |  BacktestStudioView  |  EquityChartView (Canvas)   |
|  QuantEngine (CSV Parser, SMA/RSI/Channel Indicators, Simulator)  |
|  QuantSyncService (Optimistic CRUD + .watch() Streams)            |
|                         |                                         |
|            Local SQLite WASM (sqlite3.wasm / db_worker.js)        |
+-------------------------+-----------------------------------------+
                          |  Serverpod 4.2 CRDT Stream
                          |  (syncOnce + syncContinuously)
                          v
+-------------------------------------------------------------------+
|                    Serverpod Backend (quant_pod_server)           |
|  EmailIdpEndpoint (Local Dev OTP Console Logging)                 |
|  serverpod_offline_sync_server (CRDT Tombstones, HLC, Spaces)     |
|                         |                                         |
|                    PostgreSQL 16                                  |
+-------------------------------------------------------------------+
```

### Synced CRDT Data Models (`quant_pod_server/lib/src/models/`)

| Model | Table | Purpose |
| --- | --- | --- |
| `CsvDataset` | `csv_datasets` | Stored market OHLCV / operational CSV payloads, column headers, row count, and date span (`unique(per=spaceId)` on `name`). |
| `StrategyRule` | `strategy_rules` | Tunable rule type, JSON parameters, capital, and position sizing (`unique(per=spaceId)` on `name`). |
| `BacktestRun` | `backtest_runs` | Summary KPIs (`finalEquity`, `totalReturnPct`, `maxDrawdownPct`, `sharpeRatio`, `winRatePct`) and serialized equity/drawdown curve (`deferred` Cascade FKs to `csv_datasets` & `strategy_rules`, `unique(per=spaceId)` on `runCode`). |
| `SimulatedTrade` | `simulated_trades` | Individual entry/exit executions, quantities, net PnL, and exit reason (`signal`, `stop_loss`, `take_profit`, `end_of_data`) with `deferred` Cascade FK to `backtest_runs`. |

---

## Monorepo Structure

```text
quant_pod/
├── quant_pod_server/      # Serverpod 4.2 backend, .spy.yaml CRDT models, PostgreSQL migrations & tests
├── quant_pod_client/      # Generated Serverpod client protocol, SQLite client migrations & offline-sync bindings
├── quant_pod_flutter/     # Flutter Web terminal UI, QuantEngine simulator, QuantSyncService & widget/unit tests
├── pubspec.yaml           # Dart workspace root
└── README.md
```

---

## Local Setup & Running

### Prerequisites
- Dart SDK `^3.12.2` & Flutter SDK `^3.44.4`
- Docker Desktop (for local PostgreSQL 16)
- Serverpod CLI (`4.2.0`)

### 1. Start PostgreSQL
```bash
cd quant_pod_server
docker compose up --build --detach
```

### 2. Generate Code & Apply Migrations
```bash
cd quant_pod_server
dart pub get
serverpod generate
dart run bin/main.dart --apply-migrations
```

*(When running in development mode, the server runs on `http://localhost:8080/` and prints Email OTP verification codes directly to the console.)*

### 3. Run the Flutter Web App
```bash
cd quant_pod_flutter
flutter pub get
flutter run -d chrome
```

---

## Running Automated Tests & Static Analysis

### Server Tests & Analysis
```bash
cd quant_pod_server
dart analyze
dart test
```

### Flutter Unit, Engine & Widget Tests
```bash
cd quant_pod_flutter
flutter analyze
flutter test
```
