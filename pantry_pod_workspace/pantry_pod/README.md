# PantryPod

**Local-First Recipe Vault, Pantry Inventory & Smart Grocery List** built with **Flutter Web**, **Serverpod 4.2**, and native **CRDT offline sync**.

Every recipe edit, serving-size adjustment, pantry deduction, and grocery check-off runs instantly against a persistent browser-side **SQLite (WASM)** database and replicates bidirectionally to **PostgreSQL** whenever the server is reachable.

---

## Key Features

- **Local-First CRDT Sync** — Offline-first reads/writes powered by Serverpod 4.2's `serverpod_offline_sync` engine with column-level LWW merging, tombstones, space-scoped unique constraints, and deferred cascading FKs.
- **Interactive Serving Scaler** — Stepper (`-` / `+`) and quick multiplier presets (`0.5x`, `1x`, `2x`, `4x`) that live-scale every ingredient quantity without repeating floating-point noise (`1.3333333333` → `1.33`).
- **Compatible Unit Conversion & Pantry Matching** — Automatic conversions across `g ↔ kg`, `ml ↔ l`, `tsp ↔ tbsp`, and `cup` so a recipe needing `500 g` accurately recognizes `1 kg` stocked in the pantry as **In Stock** and calculates exact deficits.
- **Smart Grocery Merge** — Adding missing/low ingredients from a recipe merges deficit quantities into existing unchecked grocery rows sharing the same `normalizedName` and compatible unit instead of creating duplicates.
- **One-Click Cook & Restock Workflows** —
  - `Add Missing` pushes only scaled deficits to the Smart Grocery List.
  - `Cook & Deduct` deducts scaled requirements from Pantry Inventory, clamped strictly at `0`.
  - `Move Checked to Pantry` increments matching pantry items (or creates new ones) and deletes checked grocery rows.
- **Culinary-Telemetry Dark UI** — High-contrast obsidian/charcoal surfaces (`#0B0E14`, `#121722`, `#181F2E`), crisp 1px borders (`#242D40`), semantic neon accents (emerald `#00FF66`, crimson `#FF0055`, amber `#FFB020`, cyan `#00D4FF`), and tabular monospace typography (`JetBrains Mono` with `FontFeature.tabularFigures()`).
- **UTF-8 BOM CSV Export** — One-click export via `package:web` downloading both Smart Grocery List and Pantry Inventory (`recordType,name,quantity,unit,aisle,status,expiresAt,updatedAt`) with a `\uFEFF` BOM prefix for clean Unicode rendering in Microsoft Excel on Windows.
- **Keyboard-Driven UX** — `N` / `Ctrl+N` (New Recipe), `Ctrl+K` / `Cmd+K` (Focus Search), `Esc` (Close Modal / Inspector Drawer).

---

## Local-First CRDT Architecture

```mermaid
flowchart LR
  subgraph Client["Flutter Web Client"]
    UI["PantryShell & Views"]
    Engine["PantryEngine (pure Dart)"]
    SQLite["Local SQLite (WASM + IndexedDB)"]
  end

  subgraph Sync["Serverpod 4.2 Offline Sync"]
    Stream["CRDT Sync Stream (syncOnce -> syncContinuously)"]
  end

  subgraph Backend["Serverpod Server"]
    API["Email OTP Auth & Sync Endpoints"]
    PG["PostgreSQL (CRDT + Domain Tables)"]
  end

  UI --> Engine
  UI <-->|Optimistic writes + watch| SQLite
  SQLite <-->|HLC deltas & tombstones| Stream
  Stream <--> API
  API <--> PG
```

### Synced CRDT Data Models (`database: sync`)

| Model | Table | Key Constraints |
| --- | --- | --- |
| `Recipe` | `recipes` | `unique(per=spaceId)` on `title`, `baseServings` default `2`, `isFavorite` default `false` |
| `RecipeIngredient` | `recipe_ingredients` | `recipeId` FK → `recipes` (`DEFERRABLE INITIALLY DEFERRED`, `ON DELETE CASCADE`) |
| `PantryItem` | `pantry_items` | `unique(per=spaceId)` on `normalizedName`, `lowStockThreshold` default `1.0`, optional `expiresAt` |
| `GroceryItem` | `grocery_items` | Optional `sourceRecipeId` FK → `recipes` (`ON DELETE CASCADE`), `isChecked` default `false` |

### Sync State Machine

1. Opens per-user SQLite CRDT session via `client.createSyncSession(...)` (persisted across reloads via `web/sqlite3.wasm` and `web/db_worker.js`).
2. Seeds starter demo data on first launch when the local vault is empty (4 recipes, 10 pantry items with low-stock/expiring examples, 4 grocery items).
3. Runs `client.offlineSync.syncOnce(session)` → transitions to **SYNCED** → opens `client.offlineSync.syncContinuously(session)`.
4. Falls back cleanly to **OFFLINE** with bounded backoff retry if the backend is unreachable; halts retries on fatal schema-hash mismatch or integrity errors.
5. All CRDT updates use column-narrowed writes (`updateById` / `updateRow(..., columns: ...)`) so concurrent edits to different columns both survive.

---

## Scaling, Unit Conversion & Reconciliation Math

Implemented in `pantry_pod_flutter/lib/services/pantry_engine.dart`:

- **Scaling:** `scaleQuantity(baseQty, baseServings, targetServings)` computes `baseQty * (targetServings / baseServings)` rounded to 2 decimal places (with zero-guards preventing division by zero).
- **Unit Conversion:**
  - Mass: `g ↔ kg` (`1 kg = 1000 g`)
  - Volume: `ml ↔ l` (`1 l = 1000 ml`), `tsp ↔ tbsp` (`1 tbsp = 3 tsp`), `cup` (`240 ml`)
- **Readiness & Deficit Calculation:** Each scaled ingredient resolves against matching `PantryItem.normalizedName` in compatible units:
  - `available >= required` → **In Stock** (`deficit = 0`)
  - `0 < available < required` → **Low** (`deficit = required - available`)
  - No match / zero stock / incompatible unit → **Missing** (`deficit = required`)
- **Smart Grocery Merge:** Deficit quantities merge into existing unchecked `GroceryItem` rows matching `normalizedName` with a compatible unit (converted into the existing row's unit). Checked items are never merged into.
- **Deduction Clamping:** `computeDeductedQuantity(...)` deducts converted quantities from pantry stock and clamps strictly at `0`.

---

## Monorepo Layout

```text
pantry_pod/
├── pantry_pod_server/              # Serverpod 4.2 backend, PostgreSQL migrations & tests
│   ├── config/generator.yaml       # Registers serverpod_offline_sync (nickname: offline_sync)
│   ├── lib/server.dart             # Auth setup + local dev email OTP console logging
│   ├── lib/src/models/             # 4 synced .spy.yaml CRDT models
│   ├── migrations/                 # Generated PostgreSQL + CRDT/sync migrations
│   └── test/                       # Protocol, serialization, migration & endpoint tests
├── pantry_pod_client/              # Generated Serverpod client & SQLite migrations
│   └── lib/migrations/             # Generated client SQLite CRDT migrations
├── pantry_pod_flutter/             # Flutter Web app (dark culinary-telemetry UI)
│   ├── lib/main.dart               # Auth gate + PantrySyncService bootstrap
│   ├── lib/theme/pantry_theme.dart # Obsidian/neon dark theme & tabular mono typography
│   ├── lib/models/                 # PantryController interface & InMemoryPantryController
│   ├── lib/services/
│   │   ├── pantry_engine.dart      # Pure-Dart scaling, conversion, readiness, merge & CSV
│   │   ├── pantry_sync_service.dart# SQLite CRDT session, watch streams, seeding & sync
│   │   └── csv_exporter*.dart      # Conditional UTF-8 BOM CSV download via package:web
│   ├── lib/screens/                # PantryShell & themed Email OTP SignInScreen
│   ├── lib/widgets/                # RecipeVaultView, GroceryListView, PantryInventoryView, modals
│   ├── web/                        # Verified matching sqlite3.wasm & db_worker.js
│   └── test/                       # Engine unit tests & widget/state tests
└── README.md
```

---

## Local Setup & Commands

### Prerequisites
- Dart SDK `^3.12.2` & Flutter SDK (with Web enabled)
- Serverpod CLI `4.2.0`
- Docker Desktop (for local PostgreSQL)

### 1. Start PostgreSQL
```bash
cd pantry_pod_server
docker compose up --build --detach
```

### 2. Generate Code & Apply Migrations
```bash
cd pantry_pod_server
serverpod generate
dart run bin/main.dart --apply-migrations
```

### 3. Run the Server
The server runs on local development mode and prints **Email OTP / Registration / Password Reset** verification codes directly to the console:
```bash
cd pantry_pod_server
dart run bin/main.dart
```

### 4. Launch Flutter Web
```bash
cd pantry_pod_flutter
flutter run -d chrome
```

### 5. Run Analysis & Automated Tests
```bash
# Flutter unit + widget tests & static analysis
cd pantry_pod_flutter
flutter analyze
flutter test

# Server static analysis & tests (protocol/migration + embedded-Postgres integration tests)
cd pantry_pod_server
dart analyze
dart test
```

---

## Keyboard Shortcuts

| Shortcut | Action |
| --- | --- |
| `N` (outside text fields) or `Ctrl+N` / `Cmd+N` | Open **New Recipe** modal |
| `Ctrl+K` / `Cmd+K` | Focus & select search bar |
| `Esc` | Close active modal, inspector drawer, or unfocus search |

---

## License

Built as a portfolio showcase for **Local-First Flutter Web + Serverpod 4.2 CRDT** architecture.
