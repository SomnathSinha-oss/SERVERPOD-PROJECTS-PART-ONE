# StudyPod — Local-First Peer-to-Peer Study Group & Doubt Forum

**StudyPod** is a high-contrast, dark-mode **StackOverflow-lite Q&A forum** built for engineering and mathematics study groups. It runs **offline-first** inside the browser via SQLite WebAssembly and replicates seamlessly with PostgreSQL using **Serverpod 4.2's native CRDT offline-sync engine**, featuring mixed Markdown + LaTeX rendering (`flutter_math_fork`), accepted-answer pinning, deterministic reputation scoring, keyboard-driven navigation, and Excel-ready UTF-8 BOM CSV exports.

---

## Architecture Overview

Every read, write, vote, and accepted-answer toggle executes immediately against the client's local SQLite WASM vault (`sqlite3.wasm` + `db_worker.js`) with optimistic UI updates. When authenticated and reachable, Serverpod 4.2's CRDT engine replicates column-level changes continuously between client replicas and PostgreSQL:

```text
┌──────────────────────────────┐        WebSocket CRDT Stream        ┌──────────────────────────────┐
│     Flutter Web Client       │  ◄───────────────────────────────►  │     Serverpod 4.2 Server     │
│                              │   syncOnce() -> syncContinuously()  │                              │
│  StudyShell / LatexContent   │                                     │  EmailOtpIdpBaseEndpoint     │
│  StudySyncService            │                                     │  serverpod_offline_sync      │
│  Local SQLite WASM Vault     │                                     │  PostgreSQL 16 (CRDT tables) │
│  (sqlite3.wasm + db_worker)  │                                     │  (pg migrations + tombstones)│
└──────────────────────────────┘                                     └──────────────────────────────┘
```

### Key CRDT Guarantees
- **Column-level Last-Writer-Wins (LWW):** Concurrent edits to different columns both survive. Every mutation uses narrowed `updateRow(..., columns: [...])` writes inside `transactionForUser(...)`.
- **Conflict-safe Schema:** All synced `.spy.yaml` models (`database: sync`) use `UuidValue` primary keys (`random_v7`), `spaceId`-scoped unique indexes (`unique(per=spaceId)`), `DEFERRABLE INITIALLY DEFERRED` non-nullable foreign keys, and `ON DELETE CASCADE` (no `RESTRICT`).
- **Tombstone Deletes:** Deletions replicate cleanly across peers without losing history or breaking foreign-key repair.
- **Deterministic Offline Convergence:** First-run demo data uses `UUIDv5` IDs namespaced to the vault so two offline devices never create duplicate seed rows.

---

## Core Features

### Mixed Markdown + LaTeX Rendering
- Pure-Dart tokenizer (`parseLatexSegments`) in `study_pod_flutter/lib/services/study_engine.dart` splits prose into `plainText`, `inlineMath` (`$...$`), and `blockMath` (`$$...$$`) segments.
- Safely preserves escaped `\$`, unmatched `$`/`$$` signs, and currency expressions (e.g. `costs $5 and $10`) as plain text.
- Renders equations purely in Dart via `flutter_math_fork` with cyan-bordered scrollable display containers (`TeX` badge) and **graceful raw-text fallback** on malformed LaTeX (e.g. `$$\frac{1}{$$`).
- Includes a `Write` / `Preview` / `Split` LaTeX composer with cursor-aware quick snippets (`\frac{a}{b}`, `\int`, `\sum`, `V_{out}`, `e^{j\omega t}`, `\sqrt{x}`).

### Accepted-Answer Pinning & Reputation Scoring
Answers are deterministically sorted with:
1. **Accepted answer pinned first** (`isAccepted == true`) with a neon emerald `Accepted Answer (+15 rep)` banner.
2. **Highest `voteScore` descending**.
3. **`createdAt` ascending** (UUID tie-break for CRDT stability).

Reputation awards are calculated deterministically and logged as `ReputationEvent` rows:

| Action | Reputation Delta | Reason Code |
| --- | ---: | --- |
| Question upvote | `+5` | `question_upvote` |
| Answer upvote | `+10` | `answer_upvote` |
| Downvote (clamped so rep ≥ `0`) | `-2` | `downvote` |
| Answer accepted | `+15` | `answer_accepted` |
| Resolving your own doubt (first acceptance) | `+2` | `accepted_bonus` |
| Switching accepted answer | `-15` old / `+15` new | `answer_accepted` |

### High-Contrast Keyboard-Driven UX
- Obsidian/charcoal surfaces (`#0B0E14`, `#121722`, `#181F2E`), crisp 1px borders (`#242D40`), tabular monospace readouts (`JetBrains Mono`), and semantic accents: neon emerald (`#00FF66`), crimson (`#FF0055`), amber (`#FFB020`), and cyan (`#00D4FF`).
- **Keyboard shortcuts:**
  - `A` (outside text fields) or `Ctrl+N` / `Cmd+N`: Open Ask Doubt modal
  - `Ctrl+K` / `Cmd+K`: Focus & select search bar
  - `Esc`: Close modal, unfocus search, or return to Doubt Feed
- **One-click UTF-8 BOM CSV Export:** Exports filtered doubts (`questionId,subjectTag,title,authorHandle,voteScore,answerCount,isResolved,tags,createdAt`) with a leading `\uFEFF` BOM via `package:web` so Microsoft Excel on Windows renders Unicode symbols cleanly.

### First-Run Demo Vault
When a fresh local SQLite vault opens, StudyPod seeds:
- **4 study peers** (`@ananya_ece`, `@meera_math`, `@rohan_algo`, `@kabir_emb`).
- **4 LaTeX-rich doubts:** Wien-bridge oscillator ($f_0 = \frac{1}{2\pi RC}$), Fourier transform of a rectangular pulse, Gauss–Seidel convergence condition, and Dijkstra vs. Bellman-Ford complexity.
- **6 answers** (2 already accepted) and matching `ReputationEvent` logs.

---

## Monorepo Layout

```text
study_pod/
├── pubspec.yaml                       # Dart pub workspace root
├── study_pod_server/                  # Serverpod 4.2 backend & PostgreSQL CRDT sync
│   ├── config/generator.yaml          # Registers serverpod_offline_sync (offline_sync)
│   ├── docker-compose.yaml            # PostgreSQL 16 (dev :8090, test :9090)
│   ├── lib/server.dart                # Auth (email OTP console logging) & cloud storage
│   ├── lib/src/models/                # Synced CRDT models (.spy.yaml)
│   │   ├── study_member.spy.yaml
│   │   ├── doubt_question.spy.yaml
│   │   ├── doubt_answer.spy.yaml
│   │   └── reputation_event.spy.yaml
│   ├── migrations/                    # Generated PostgreSQL + CRDT migrations
│   └── test/                          # Protocol, migration & integration tests
├── study_pod_client/                  # Generated Serverpod client + SQLite migrations
│   ├── lib/src/protocol/              # Generated models, syncTables & createSyncSession()
│   └── lib/migrations/                # Generated SQLite client migrations
└── study_pod_flutter/                 # Flutter Web UI + offline-first engine
    ├── web/                           # Verified sqlite3.wasm & db_worker.js assets
    ├── lib/theme/study_theme.dart     # Design tokens & ThemeData.dark
    ├── lib/services/
    │   ├── study_engine.dart          # LaTeX tokenizer, rep rules & answer sorter
    │   └── study_sync_service.dart    # Local SQLite CRDT session & continuous sync
    ├── lib/controllers/               # StudyController interface + InMemory seed
    ├── lib/screens/                   # StudyShell & Email OTP SignInScreen
    ├── lib/widgets/                   # DoubtFeed, LatexContentView, ReputationBoard, CheatSheet
    ├── lib/utils/                     # Formatters, UTF-8 BOM CSV builder & web downloader
    └── test/                          # Unit & widget tests
```

---

## Local Setup & Commands

### Prerequisites
- Dart SDK `^3.12.2` & Flutter SDK `^3.44.4`
- Serverpod CLI (`4.2.0`)
- Docker Desktop (for local PostgreSQL)

### 1. Start PostgreSQL
```bash
cd study_pod_server
docker compose up --build --detach
```

### 2. Generate Code & Apply Migrations
```bash
cd study_pod_server
serverpod generate
dart run bin/main.dart --apply-migrations
```

*(Note: in development mode, email OTP verification codes print directly to the server console via `session.alert`.)*

### 3. Run the Flutter Web App
```bash
cd study_pod_flutter
flutter run -d chrome
```

To explore immediately without starting PostgreSQL, click **Open Local Offline Vault** on the sign-in screen — all doubts, answers, votes, and accepted answers persist locally in SQLite WASM across reloads (`F5`) and sync cleanly once authenticated against a live server.

---

## Verification & Automated Tests

```bash
# Backend protocol, CRDT migration integrity & endpoint integration tests
cd study_pod_server
dart analyze
dart test

# Frontend static analysis, unit tests & widget tests
cd study_pod_flutter
flutter analyze
flutter test
```

> **Test Coverage Highlights**
> - `study_pod_flutter/test/study_engine_test.dart`: LaTeX tokenizer (prose, inline, multi-line block, unmatched `$`, currency, malformed TeX), reputation rules (`+5`, `+10`, `-2` clamped ≥ `0`, `+15`/`+2`, accepted-answer swap), deterministic answer sorting, and UTF-8 BOM CSV export.
> - `study_pod_flutter/test/study_widgets_test.dart`: `LatexContentView` rendering & syntax-error fallback, `StudyShell` subject filtering, empty search-match reset flow, and empty-vault rendering.
> - `study_pod_server/test/crdt_protocol_test.dart`: JSON round-trips for all 4 synced models plus server PostgreSQL & client SQLite migration integrity checks (`spaceId` uniqueness, `DEFERRABLE INITIALLY DEFERRED`, `ON DELETE CASCADE`, no `RESTRICT`, and CRDT metadata tables).
