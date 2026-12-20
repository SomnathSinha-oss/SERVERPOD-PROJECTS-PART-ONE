# SplitPod

**SplitPod** is an offline-first split-bill and shared expense tracker inspired by Splitwise, built as a full-stack **Flutter Web + Serverpod 4.2 CRDT** monorepo. Log expenses and compressed receipt photos completely offline in browser-backed SQLite (WASM), collaborate seamlessly via conflict-free replication to PostgreSQL, and collapse messy group debts into the minimum number of transfers using a pure-Dart **Min-Cash-Flow** graph algorithm.

---

## Architecture: Local-First CRDT Sync

Every user mutation executes immediately against the browser's local **SQLite (WASM + OPFS/worker)** database and replicates asynchronously to **PostgreSQL** via Serverpod 4.2's native `serverpod_offline_sync` CRDT engine:

```
┌────────────────────────────────────────┐         ┌──────────────────────────────────────┐
│          Flutter Web Client            │         │         Serverpod 4.2 Server         │
│                                        │         │                                      │
│  SplitShell (3-Pane Dark Finance UI)   │         │  EmailOtpIdpBaseEndpoint (Auth)      │
│    ▲              │                    │         │  OfflineSync Interceptor             │
│    │ watch()      ▼ ORM CRUD           │         │  CRDT Metadata & Conflict Repair     │
│  SplitSyncService (State Machine)      │         │    ▲                                 │
│    ▲              │                    │         │    │                                 │
│    ▼              ▼                    │         │    ▼                                 │
│  Local SQLite (sqlite3.wasm + worker)  │◄───────►│  PostgreSQL (Authoritative Replica)  │
└────────────────────────────────────────┘  CRDT   └──────────────────────────────────────┘
                                           Deltas
                                   syncOnce + syncContinuously
```

### CRDT Guarantees & Schema Rules
- **Per-column Last-Writer-Wins (LWW):** Concurrent edits to different columns on the same expense both survive; updates narrow `columns:` explicitly to prevent overwriting untouched fields.
- **Tombstone Deletes:** Rows remain hidden via CRDT tombstones rather than hard deletes.
- **Deferred Foreign Keys & Cascade:** All non-nullable FKs use `DEFERRABLE INITIALLY DEFERRED` and `ON DELETE CASCADE` (never `RESTRICT`) so out-of-order sync batches merge cleanly before commit.
- **Deterministic UUIDv5 Join IDs:** `expense_splits` rows derive their primary key via `Uuid().v5obj(expenseId.uuid, 'member:${memberId.uuid}')` so concurrent split writes for the same `(expenseId, memberId)` deduplicate cleanly without violating Serverpod 4.2 unique index conflict-repair rules.
- **Space Isolation:** Every synced table belongs to an `offline_sync_spaces` row (`spaceId`), and `group_members` scopes uniqueness to `(spaceId, groupId, displayName)`.

---

## Monorepo Structure

```text
split_pod/
├── split_pod_server/              # Serverpod 4.2 backend, auth, CRDT models & PostgreSQL migrations
│   ├── config/generator.yaml      # Registers serverpod_offline_sync (nickname: offline_sync)
│   ├── lib/server.dart            # Serverpod bootstrap & dev OTP console logging
│   ├── lib/src/models/            # 5 database: sync .spy.yaml models
│   │   ├── expense_group.spy.yaml
│   │   ├── group_member.spy.yaml
│   │   ├── expense.spy.yaml
│   │   ├── expense_split.spy.yaml
│   │   └── settlement.spy.yaml
│   ├── migrations/                # PostgreSQL migrations (domain + crdt_* + offline_sync_* tables)
│   └── test/crdt_protocol_test.dart
│
├── split_pod_client/              # Generated Dart client, syncTables, & SQLite migrations
│   └── lib/migrations/            # STRICT SQLite client migrations mirrored from server schema
│
└── split_pod_flutter/             # High-contrast dark-mode Flutter Web workspace
    ├── web/
    │   ├── sqlite3.wasm           # Exact match for sqlite3 3.9.3
    │   └── db_worker.js           # Exact match for sqlite_async 0.14.5
    ├── lib/
    │   ├── theme/split_theme.dart # Obsidian (#0B0E14/#131722), #00FF66 emerald, #FF0055 crimson, JetBrains Mono
    │   ├── services/
    │   │   ├── debt_simplifier.dart  # Integer-cent max-heap Min-Cash-Flow engine
    │   │   ├── split_sync_service.dart # Offline-first SQLite session + sync state machine
    │   │   ├── receipt_picker*.dart  # Browser file picker + JPEG canvas compression to base64
    │   │   └── csv_exporter.dart     # One-click RFC-4180 CSV export via package:web
    │   ├── screens/
    │   │   ├── split_auth_gate.dart  # Email OTP sign-in & CRDT session lifecycle
    │   │   └── split_shell.dart      # Responsive 3-pane workspace + Ctrl+E / Ctrl+K shortcuts
    │   └── widgets/                  # Sidebar, Feed, Expense Modal, Receipt Drawer, Debt Graph Painter
    └── test/
        ├── debt_simplifier_test.dart # Unit tests: cycles, odd splits, settlements, CSV export
        └── split_ui_test.dart        # Widget tests: empty states, search filter, split validation
```

---

## How the Min-Cash-Flow Debt Simplification Works

Implemented in [`debt_simplifier.dart`](split_pod_flutter/lib/services/debt_simplifier.dart), SplitPod computes minimum settlement transfers strictly in **integer minor units (`int` cents/paise)** to eliminate floating-point rounding drift:

1. **Compute Exact Net Standing:** For every member in the group:
   - Add `expense.amountCents` to `paidByMemberId`.
   - Subtract `split.owedCents` from each `ExpenseSplit.memberId`.
   - Apply recorded `Settlement` rows (`+amountCents` to `fromMemberId`, `-amountCents` to `toMemberId`).
   - By construction, $\sum \text{net}_i \equiv 0$.
2. **Partition into Binary Max-Heaps:**
   - **Creditors** heap: all members with `net > 0`.
   - **Debtors** heap: all members with `net < 0` (stored as `-net`).
3. **Greedy Matching (`O(V log V)`):**
   - Pop the largest creditor and largest debtor.
   - Emit `SimplifiedTransfer(fromMember, toMember, min(debt, credit))`.
   - Re-insert whichever still has a non-zero remainder.
   - Repeat until both heaps are empty.

**Properties:**
- Circular debts (`A → B → C → A`) cancel completely to **0 transfers**.
- Odd splits (e.g., `₹100.00 / 3` = `10000` paise) distribute remainder cents deterministically (`3334, 3333, 3333`) with **zero cent loss**.
- At most $N - 1$ transfers are ever needed to settle $N$ active members.

---

## Key Features & Shortcuts

- **3-Pane Obsidian Finance UI:** Left group & sync explorer, center chronological expense/settlement feed with inline receipt preview drawer, right simplified-debts inspector with interactive `CustomPainter` directed graph.
- **Sync Status State Machine:** Live header pill transitions reliably between `Offline` (with queued local op count), `Syncing`, and `Synced` without hanging on reconnects.
- **Split Modes with Live Validation:** Equal, Exact Amounts, and Percentages (with real-time remaining/over-allocated delta enforcement).
- **Offline Receipt Logger:** Attach compressed JPEG receipt images (client-side HTML5 canvas resize to base64) and structured itemized notes stored directly in SQLite.
- **First-Run Demo Seeding:** Deterministic UUIDv5 seeding creates *Goa Trip 2026* (4 members, 4 interconnected expenses) when the local vault starts empty.
- **One-Click CSV Export:** Downloads expenses, settlements, simplified transfers, and member net balances as a UTF-8 CSV file.
- **Keyboard Shortcuts:**
  - `Ctrl+E` / `Cmd+E` — Open Add Expense modal
  - `Ctrl+K` / `Cmd+K` — Open Quick Group & Expense Search palette

---

## Local Setup & Commands

### Prerequisites
- Dart SDK `^3.12.2` & Flutter `^3.44.4`
- Serverpod CLI `4.2.0`
- Docker Desktop (for PostgreSQL in server mode)
- Google Chrome (for Flutter Web + SQLite WASM)

### 1. Start PostgreSQL
```bash
cd split_pod_server
docker compose up --build --detach
```

### 2. Generate Code & Apply Migrations
```bash
cd split_pod_server
serverpod generate
dart run bin/main.dart --apply-migrations
```

*(When changing `.spy.yaml` models, run `serverpod create-migration` to regenerate both server PostgreSQL and client SQLite migrations.)*

### 3. Run the Flutter Web App
```bash
cd split_pod_flutter
flutter run -d chrome
```

> **Local Dev Auth Note:** Email OTP authentication uses `ServerpodCloudEmailIdpConfig`. In `development` mode, verification codes print directly to the Serverpod server console as:
> `Login code for <email>: <code>`

---

## Running Tests & Analysis

```bash
# Server CRDT serialization & dual-migration integrity tests
cd split_pod_server
dart analyze
dart test

# Flutter static analysis, Min-Cash-Flow unit tests, & widget tests
cd ../split_pod_flutter
flutter analyze
flutter test
```
