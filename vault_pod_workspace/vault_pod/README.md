# VaultPod

A **local-first personal knowledge base and Markdown vault** (Obsidian/Notion-lite) built with **Flutter Web**, **SQLite WASM**, and **Serverpod 4.2 CRDT offline sync**.

Every note, tag, and `[[wikilink]]` is written directly to local SQLite first—so typing, searching, linking, and reading work with zero latency even offline. When authenticated, changes replicate bi-directionally to PostgreSQL using Serverpod's native Hybrid Logical Clock (HLC) CRDT engine with column-level conflict resolution.

---

## Architecture

```text
┌───────────────────────────┐        CRDT / HLC Stream        ┌──────────────────────────┐
│     Flutter Web Client    │◄───────────────────────────────►│     Serverpod 4.2 API    │
│  sqlite_async + WASM DB   │   syncContinuously / syncOnce   │  serverpod_offline_sync  │
│  Reactive ORM watch()     │                                 │  PostgreSQL + Migrations │
└───────────────────────────┘                                 └──────────────────────────┘
```

- **Local-First Storage**: `client.createSyncSession(...)` wraps a browser SQLite database (`sqlite3.wasm` + `db_worker.js`) so CRUD and `watch()` queries execute locally.
- **Column-Level CRDT Merges**: Updates target only changed columns (`columns: (t) => [t.title, t.updatedAt]`), allowing concurrent offline edits across devices to merge cleanly.
- **Deterministic UUIDv5 Join Keys**: `tags`, `note_tags`, and `note_links` use UUIDv5 identifiers derived from parent/space IDs so offline creations converge on a single row without duplicate-key collisions.
- **Soft-Delete Tombstones & Cascade**: All domain foreign keys use `DEFERRABLE INITIALLY DEFERRED` and `ON DELETE CASCADE`.

---

## Monorepo Structure

```text
vault_pod/
├── vault_pod_server/        # Serverpod 4.2 backend, CRDT .spy.yaml models, PostgreSQL migrations & tests
│   ├── config/              # Server & generator configuration (offline_sync module registered)
│   ├── lib/src/models/      # Synced models: note, tag, note_tag, note_link (database: sync)
│   ├── migrations/          # Generated PostgreSQL + CRDT metadata migrations
│   └── test/                # CRDT model/migration tests & Serverpod integration tests
├── vault_pod_client/        # Generated Serverpod client, protocol models, & SQLite migrations
└── vault_pod_flutter/       # Responsive dark-mode Flutter Web application
    ├── lib/controllers/     # VaultController contract, InMemory & SyncVaultController
    ├── lib/models/          # UI models & Markdown snippet/wikilink text utilities
    ├── lib/screens/         # Responsive 3-pane VaultShell + keyboard shortcuts
    ├── lib/services/        # VaultSyncService, WikilinkParser, & package:web .md exporter
    ├── lib/theme/           # High-contrast dark obsidian/slate design system (VaultTheme)
    ├── lib/widgets/         # Sidebar, Markdown editor/preview, Inspector, Quick Switcher, Auth dialog
    ├── web/                 # Flutter Web shell + ABI-matched sqlite3.wasm & db_worker.js
    └── test/                # Unit & widget tests (wikilinks, filtering, snippet rendering)
```

---

## Key Features

- **Offline-First Markdown Editing**: Monospace JetBrains Mono editor paired with live GitHub Flavored Markdown preview (`Edit` | `Split` | `Preview`) with a resizable split divider and debounced auto-save.
- **`[[Wikilinks]]` & Graph Edges**: Supports `[[Note Title]]` and `[[Note Title|Alias]]` rendered as clickable pills. Links are parsed on save and reconciled into `note_links` automatically.
- **Live Backlinks & Context Inspector**: Lists incoming backlinks with snippet context, outgoing links with one-click creation for unresolved targets, and note stats (word count, character count, reading time, timestamps).
- **Tags & Instant Search**: Color-coded `#tag` chips with collapsible filter strip, grouped **Pinned** / **All Notes** sections sorted by `updatedAt`, and instant title/content search.
- **Keyboard-First Command Palette**:
  - `Ctrl+K` / `Cmd+K` — Quick Switcher (jump to or create notes)
  - `Ctrl+N` / `Cmd+N` — Create new note
  - `Ctrl+Shift+P` / `Cmd+Shift+P` — Toggle Split / Preview mode
  - `Ctrl+\` / `Cmd+\` — Toggle Vault Explorer sidebar
  - `Ctrl+Shift+I` / `Cmd+Shift+I` — Toggle Context Inspector
- **Local `.md` Export**: Download any note as a clean Markdown file directly from the browser via `package:web`.
- **Auth & Live Sync Status Pill**: Runs cleanly in an offline local demo vault before sign-in; signing in activates continuous bi-directional Serverpod CRDT replication with dynamic `Synced` / `Syncing` / `Offline` / `Error` feedback and manual sync trigger.
- **First-Run Seeding**: Automatically seeds 3 interconnected starter notes (`Welcome to VaultPod`, `Architecture Notes`, `Daily Scratchpad`) when a local vault starts empty.

---

## Local Setup

### Prerequisites
- Dart SDK `^3.12.2` / Flutter SDK `^3.44.4`
- Serverpod CLI `4.2.0`
- Docker (for PostgreSQL)

### 1. Start PostgreSQL
```bash
cd vault_pod_server
docker compose up --build --detach
```

### 2. Generate Code & Apply Migrations
```bash
serverpod generate
dart run bin/main.dart --apply-migrations
```

### 3. Run the Flutter Web App
In a new terminal:
```bash
cd vault_pod_flutter
flutter run -d chrome
```

> **Web SQLite Assets:** `vault_pod_flutter/web/` already includes `sqlite3.wasm` (`sqlite3-3.9.3`) and an ABI-matched `db_worker.js` compiled from `sqlite_async-0.14.5` against the workspace lockfile.

---

## Verification & Testing

```bash
# Backend model, migration & integration tests
cd vault_pod_server
dart test

# Frontend static analysis, unit & widget tests
cd ../vault_pod_flutter
flutter analyze
flutter test
```
