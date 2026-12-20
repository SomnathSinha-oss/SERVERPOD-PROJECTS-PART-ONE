# HabitPod

**HabitPod** is an offline-first personal habit & streak engine built with **Flutter Web** and **Serverpod 4.2 CRDT Offline Sync**. It combines flexible daily, specific-weekday, and weekly-quota scheduling with an interactive 52-week GitHub-style contribution heatmap, streak-freeze protection, milestone tracking, and instant local SQLite persistence.

---

## Architecture

HabitPod uses Serverpod 4.2's native column-level Last-Writer-Wins (LWW) CRDT engine with Hybrid Logical Clocks (HLCs) and tombstone deletes. Every read and write hits local SQLite first, then replicates transparently once connectivity is available.

```text
┌──────────────────────────────────────────────────────────────────────┐
│                      habit_pod_flutter (Web)                         │
│   3-Pane Obsidian UI • 52-Week Heatmap • DST-Safe Streak Engine      │
│   UTF-8 BOM CSV Export • Keyboard Shortcuts (Ctrl/Cmd+N, Ctrl/Cmd+K) │
└───────────────────────────────┬──────────────────────────────────────┘
                                │  Reactive ORM watch() + CRUD
                                ▼
┌──────────────────────────────────────────────────────────────────────┐
│             Local SQLite CRDT Vault (sqlite3.wasm + OPFS)            │
│   habits • habit_check_ins • habit_milestones • crdt_* metadata      │
│   Deterministic UUIDv5 IDs • Column-Narrowed CRDT Updates            │
└───────────────────────────────┬──────────────────────────────────────┘
                                │  syncOnce() → syncContinuously()
                                │  Serverpod 4.2 CRDT Stream (HLC)
                                ▼
┌──────────────────────────────────────────────────────────────────────┐
│                    habit_pod_server (PostgreSQL)                     │
│   Email OTP Auth • Space-Scoped Sync Ownership • Dual Migrations     │
│   PostgreSQL 16 + crdt_data_rows / fields / tombstone                │
└──────────────────────────────────────────────────────────────────────┘
```

### Monorepo Structure

```text
habit_pod/
├── habit_pod_server/              # Serverpod 4.2 backend, auth & CRDT models
│   ├── config/generator.yaml      # Registers serverpod_offline_sync (offline_sync)
│   ├── lib/server.dart            # Local dev OTP stdout/alert logger + cloud fallback
│   ├── lib/src/models/            # database: sync (.spy.yaml) CRDT schemas
│   │   ├── habit.spy.yaml
│   │   ├── habit_check_in.spy.yaml
│   │   └── habit_milestone.spy.yaml
│   ├── migrations/                # PostgreSQL migrations
│   └── test/                      # Protocol, migration & endpoint tests
├── habit_pod_client/              # Generated Dart client + SQLite sync migrations
│   └── lib/migrations/            # STRICT SQLite client migrations
└── habit_pod_flutter/             # Flutter Web app & design system
    ├── lib/theme/habit_theme.dart # Obsidian/charcoal dark theme & emerald heatmap scale
    ├── lib/services/
    │   ├── streak_engine.dart     # Pure-Dart DST-safe streak & 52-week heatmap engine
    │   ├── habit_sync_service.dart# SQLite CRDT session, CRUD, seeding & sync FSM
    │   └── csv_export_service.dart# UTF-8 BOM CSV export via package:web
    ├── lib/controllers/           # HabitController, SyncedHabitController, InMemory
    ├── lib/screens/               # SignInScreen (email OTP) & 3-pane HabitShell
    ├── lib/widgets/               # Heatmap, completion ring, check-in card, modal, charts
    └── test/                      # Unit & widget test suites
```

---

## Key Features

### Flexible Streak Engine (`streak_engine.dart`)
All calculations operate on normalized local `YYYY-MM-DD` date keys using UTC-midnight arithmetic to avoid timezone/DST off-by-one errors:

- **Daily (`daily`)** — Counts consecutive completed days up to today (leaving today pending does not prematurely break yesterday's streak).
- **Specific Weekdays (`specific_days`, e.g. Mon–Fri or Mon/Wed/Fri)** — Automatically skips unscheduled off-days so rest days never reset a streak.
- **Weekly Quota (`weekly`, e.g. `4x/wk`)** — Evaluates ISO weeks (`Mon–Sun`), counting consecutive weeks hitting `targetPerPeriod` while treating the current in-progress week gracefully.
- **Streak Freezes** — Each habit has a monthly freeze allowance (`freezeAllowancePerMonth`). Frozen days bridge streaks without breaking or inflating counts, render in neon cyan (`#00D4FF`), and are excluded from 30-day failure denominators.
- **Milestones** — Automatically evaluates and persists `streak_7`, `streak_30`, `streak_100`, and `total_50` using deterministic UUIDv5 IDs (`ignoreConflicts: true`).

### 52-Week Contribution Heatmap
- Custom `CustomPainter` matrix spanning the trailing 52 ISO weeks with month and weekday labels.
- 5-level GitHub-style neon emerald scale: `#161B22` → `#0E4429` → `#006D32` → `#26A641` → `#00FF66`.
- Toggle between **All Habits** aggregate intensity and an **isolated single habit** view.
- Hover tooltips (`Dec 19, 2026 • 4/5 completed`) and click-to-toggle check-in for any past or current date.

### Offline-First Sync & Auth
- Local SQLite opens immediately via `client.createSyncSession(...)` (scoped per authenticated user ID), persisting habits, check-ins, freezes, notes, and milestones locally across browser reloads.
- First-run seeding populates 4 demo habits (`Deep Work (2h)`, `Strength Training`, `GATE ECE Practice`, `Evening Reading`) with ~60 days of history when the local vault is empty.
- Sync state machine runs `await client.offlineSync.syncOnce(session)` to transition reliably to green **Synced**, then attaches `syncContinuously(session)` with bounded backoff reconnect on disconnect.
- Local development email OTP codes are logged cleanly to both Serverpod CLI alerts and stdout (`[HabitPod Auth] ...`).

### Keyboard Shortcuts & Export
- `Ctrl+N` / `Cmd+N` — Open the **New Habit** modal.
- `Ctrl+K` / `Cmd+K` — Focus & select **Habit Search**.
- **Export CSV** — One-click download (`habitpod_export_YYYY-MM-DD.csv`) prefixed with a UTF-8 BOM (`\uFEFF`) for clean Unicode rendering in Windows Excel.

---

## Local Setup

### Prerequisites
- Dart SDK `^3.12.2` & Flutter SDK `^3.44.4`
- Serverpod CLI `4.2.0`
- Docker Desktop (for PostgreSQL in development mode)

### 1. Start PostgreSQL
```bash
cd habit_pod_server
docker compose up --build --detach
```

### 2. Generate Code & Apply Migrations
```bash
cd habit_pod_server
serverpod generate
dart run bin/main.dart --apply-migrations
```

### 3. Run the Flutter Web App
```bash
cd habit_pod_flutter
flutter run -d chrome
```

Sign in with any email address using the email OTP flow. During local development, the 6-digit verification code is printed directly in the server console (`[HabitPod Auth] OTP login code for <email>: <code>`).

---

## Running Tests & Static Analysis

```bash
# Backend protocol, migration & endpoint tests
cd habit_pod_server
dart analyze
dart test

# Frontend analysis, streak engine unit tests & widget tests
cd habit_pod_flutter
flutter analyze
flutter test
```
