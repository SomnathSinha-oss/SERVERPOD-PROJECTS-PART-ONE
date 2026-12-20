# PosPod — Local-First Small-Shop POS & Inventory Manager

**PosPod** is a keyboard-driven, offline-first Point of Sale (POS) and inventory management platform built with **Flutter Web** and **Serverpod 4.2**'s native CRDT offline-sync engine. Every sale, barcode scan, stock deduction, and restock executes immediately against an in-browser SQLite vault (`sqlite3.wasm` + `db_worker.js`), generates printable PDF invoices completely client-side, and replicates seamlessly to PostgreSQL once connectivity returns.

---

## Architecture Overview

```text
+-----------------------------------+         CRDT Sync Stream          +----------------------------------+
|     Flutter Web Terminal          |  <----------------------------->  |       Serverpod 4.2 Server       |
|  (pos_pod_flutter)                |     syncOnce / syncContinuously   |     (pos_pod_server)             |
|                                   |                                   |                                  |
|  - PosShell (Shortcuts & Scanner) |   OfflineSyncDatabaseSession      |  - Email OTP / Password Auth     |
|  - PosEngine (Tax/Margin/Totals)  |   +---------------------------+   |  - serverpod_offline_sync engine |
|  - InvoicePdfService (PDF + CSV)  |   |   Local SQLite (WASM)     |   |  - PostgreSQL + CRDT metadata    |
|  - PosSyncService (State Machine) |   |   product_skus            |   |    (crdt_data_rows / fields /    |
|                                   |   |   sale_invoices           |   |     tombstone / spaces)          |
|  Dark-Mode Retail Terminal UI     |   |   sale_line_items         |   +----------------------------------+
|  Obsidian #0B0E14 / Emerald #00FF66   |   stock_adjustments       |
+-----------------------------------+   +---------------------------+
```

### Why Local-First CRDT?
- **Zero-latency checkout:** Cashiers never wait on network round-trips during peak counter traffic.
- **Resilient offline operation:** All writes land in persistent client-side SQLite first and survive browser reloads (`F5`).
- **Conflict-safe replication:** Models use `database: sync` with `UuidValue` primary keys, `spaceId`-scoped unique indexes, `DEFERRABLE INITIALLY DEFERRED` foreign keys (`onDelete=Cascade`), and narrow column updates (`columns: (t) => [...]`) so concurrent edits to different fields merge cleanly.
- **Deterministic first-run seeding:** User-scoped `UUIDv5` seed IDs prevent duplicate conflicts across devices.

---

## Key Features

- **Barcode-Ready POS Terminal (`PosTerminalView`)**
  - Dedicated quick-scan input (`F2` / `Ctrl+B`) matches either EAN barcode or SKU code on `Enter` with emerald/crimson visual feedback.
  - Responsive catalog grid with category filters, fast search, cart quantity badges (`×N`), and disabled `OUT OF STOCK` tiles when `stockQuantity == 0`.
  - Live billing deck with inline quantity steppers (capped at available stock), optional customer name/phone, flat discount input (clamped to never exceed `subtotal + taxTotal`), and `Cash` / `UPI` / `Card` payment selector.
  - `Ctrl+Enter` shortcut completes the sale and downloads the PDF invoice immediately.
- **Inventory & Low-Stock Alerts (`InventoryView`)**
  - Filterable table (`All`, `Low Stock`, `Out of Stock`, category, search) showing SKU code, barcode, cost/unit price, margin %, current stock vs. threshold, and status badge.
  - Inline **`+ Restock`** modal records a `StockAdjustment` (`restock` or `audit`) with projected stock preview.
  - Inline **`Edit SKU`** and sidebar **`+ New SKU`** modals with live estimated margin calculation.
- **Stock Adjustment Ledger & Sales Analytics (`SalesSummaryView`)**
  - Every sale logs negative `StockAdjustment` rows (`reason: 'sale'`) and clamps stock `>= 0`.
  - Daily Summary KPI cards: Gross Revenue, Net Profit (`(unitPrice - costPrice) * qty`), Bills Count, Avg Basket Value, and Payment Method Split bar (`Cash` / `UPI` / `Card`).
  - Interactive 7-day revenue bar chart with tooltips and ranked Top Selling SKUs list.
  - Searchable, filterable Invoice Ledger with one-click **`Download PDF`** regeneration for any past invoice.
- **100% Offline PDF Invoices & UTF-8 BOM CSV Export (`InvoicePdfService`)**
  - Pure-Dart `package:pdf` A4 invoices generated client-side (zero server round-trips) and downloaded immediately as `<invoiceNumber>.pdf`.
  - One-click **Export CSV** downloads a UTF-8 BOM (`\uFEFF`) unified inventory + sales snapshot (`pospod_export_YYYY-MM-DD.csv`) tailored for clean Unicode rendering in Microsoft Excel on Windows.
- **High-Contrast Retail-Terminal Design System (`PosTheme`)**
  - Obsidian/charcoal surfaces (`#0B0E14`, `#121722`, `#181F2E`), crisp 1px borders (`#242D40`), tabular monospace figures, and semantic neons: emerald (`#00FF66`) for checkout/in-stock/synced, crimson (`#FF0055`) for out-of-stock/voids, amber (`#FFB020`) for low-stock/offline, and cyan (`#00D4FF`) for barcode focus rings & UPI/card badges.

---

## Keyboard Shortcuts

| Shortcut | Action |
| --- | --- |
| `F2` or `Ctrl+B` (`Cmd+B`) | Focus Barcode / SKU Quick-Scan input |
| `Ctrl+Enter` (`Cmd+Enter`) | Complete active POS checkout & download PDF |
| `Esc` | Close active modal dialog or unfocus scanner |

---

## Monorepo Layout

```text
pos_pod/
├── pos_pod_server/                 # Serverpod 4.2 backend & PostgreSQL migrations
│   ├── config/generator.yaml       # Registers serverpod_offline_sync module
│   ├── lib/server.dart             # Server bootstrap & dev email OTP console alerts
│   ├── lib/src/models/             # Synced CRDT .spy.yaml models:
│   │   ├── product_sku.spy.yaml    #   table: product_skus
│   │   ├── sale_invoice.spy.yaml   #   table: sale_invoices
│   │   ├── sale_line_item.spy.yaml #   table: sale_line_items
│   │   └── stock_adjustment.spy.yaml # table: stock_adjustments
│   ├── migrations/                 # PostgreSQL server migrations
│   └── test/                       # Protocol, CRDT serialization & migration tests
├── pos_pod_client/                 # Generated Serverpod client & SQLite migrations
│   ├── lib/migrations/             # Generated client SQLite schema migrations
│   └── lib/src/protocol/           # Generated ORM classes & syncTables registry
└── pos_pod_flutter/                # Flutter Web POS client (dark-mode terminal)
    ├── lib/main.dart               # App entry, PosTheme.dark(), auth gate & vault boot
    ├── lib/theme/pos_theme.dart    # Obsidian/neon retail-terminal design system
    ├── lib/controllers/            # PosController contract, DTOs & formatters
    ├── lib/screens/                # PosShell workspace & dark SignInScreen
    ├── lib/widgets/                # Terminal, Inventory, Sales/Summary, Badges, Modals
    ├── lib/services/               # PosEngine, InvoicePdfService, PosSyncService
    ├── web/sqlite3.wasm & db_worker.js # Verified WASM SQLite runtime assets
    └── test/                       # Unit & widget tests
```

---

## Local Setup

### Prerequisites
- Dart SDK `^3.12.2` & Flutter SDK `^3.44.4`
- Serverpod CLI `4.2.0`
- Docker Desktop (for local PostgreSQL via `docker-compose.yaml`)

### 1. Start PostgreSQL
```bash
cd pos_pod_server
docker compose up --build --detach
```

### 2. Generate Code & Apply Migrations
```bash
cd pos_pod_server
serverpod generate
dart run bin/main.dart --apply-migrations
```

*(Local development email OTP verification codes are logged directly to the Serverpod server console via `session.alert` in development mode.)*

### 3. Run the Flutter Web Terminal
```bash
cd pos_pod_flutter
flutter pub get
flutter run -d chrome
```

### 4. Run Tests & Static Analysis
```bash
# Backend protocol & CRDT migration tests (embedded PostgreSQL, no Docker needed)
cd pos_pod_server
dart analyze
dart test

# Flutter unit tests, widget tests & static analysis
cd pos_pod_flutter
flutter analyze
flutter test
```
