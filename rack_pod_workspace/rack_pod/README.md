# RackPod

**RackPod** is a local-first **Home-Lab & Server Asset Manager / IPAM** built with **Flutter Web** and **Serverpod 4.2**. Track bare-metal hosts, VMs, SBCs, NAS appliances, routers, Docker port mappings, IPv4 CIDR allocations, power telemetry, and maintenance logs in one keyboard-driven dark-mode workspace.

---

## Local-First CRDT Architecture

RackPod uses Serverpod 4.2's native **`serverpod_offline_sync`** engine so every read and write runs instantaneously against a local SQLite database on the client and replicates conflict-free across devices via PostgreSQL:

```text
+-----------------------------------+        CRDT Stream         +-----------------------------------+
|      Flutter Web Client           |  syncOnce / syncContinuously|      Serverpod 4.2 Backend        |
|                                   | <=========================> |                                   |
|  RackSyncService (Optimistic UI)  |    HLC + Tombstones +       |  serverpod_offline_sync_server    |
|  OfflineSyncDatabaseSession       |    Column-Level LWW Merge   |  Email OTP Auth (IDP)             |
|  Local SQLite (sqlite3.wasm/OPFS) |                             |  PostgreSQL (lab_nodes, etc.)     |
+-----------------------------------+                             +-----------------------------------+
```

- **Column-Level Last-Writer-Wins (LWW):** Concurrent edits to different fields on a node merge cleanly without clobbering untouched columns.
- **Space-Isolated & Tombstone-Safe:** Every synced model (`LabNode`, `DockerService`, `IpAllocation`, `MaintenanceLog`) uses UUIDv7 IDs, `spaceId`-scoped unique indexes, `deferred` non-nullable foreign keys, and `onDelete=Cascade`.
- **100% Offline-First Writes:** Node edits, Docker port bindings, IP reservations, and maintenance entries persist locally in SQLite across browser reloads and automatically reconcile when connectivity returns.

---

## Core Capabilities

- **Rack Overview & Slide-Over Node Inspector:** Toggle between responsive **Cards** and **Dense Table** views displaying asset codes, hostnames, hardware form factors (`Bare Metal`, `VM`, `SBC`, `NAS`, `Router`), IP/OS/CPU/RAM/storage/wattage specs, active Docker container counts, and operational status. Click any node to edit specs, toggle status, manage inline Docker bindings, or view node-specific maintenance history.
- **IPAM Subnet Map:** Numeric IPv4 sorting (`.2` before `.10`), CIDR membership validation, per-subnet utilization telemetry, visual host-slot map, one-click **`Suggest Next Free IP`**, and automatic IP allocation synchronization when nodes are added or updated.
- **Docker Port Matrix & Collision Guard:** Global searchable port matrix with host-node filtering, host-grouping toggle, and automated **Port Collision Detection** flagging duplicate `(nodeId, hostPort, protocol)` bindings in neon crimson.
- **Cluster Telemetry & Power Estimator:** Real-time aggregation of online nodes, total RAM (`GB`), total storage (`TB`), active power draw (`W`), and estimated monthly energy consumption (`watts * 24 * 30 / 1000 kWh`).
- **Maintenance Ledger:** Chronological audit log filterable by node and event type (`OS Upgrade`, `Hardware Swap`, `Backup`, `Incident`, `Firmware`) tracking operator, downtime minutes, and notes.
- **Keyboard-Driven UX & UTF-8 BOM CSV Export:** Shortcuts for `N` / `Ctrl+N` (Add Node), `Ctrl+K` / `Cmd+K` (Focus Search), and `Esc` (Close Modal / Inspector Drawer), plus one-click **UTF-8 BOM CSV Export** (`\uFEFF` prefixed for clean Excel rendering on Windows).

---

## Monorepo Layout

```text
rack_pod/
├── rack_pod_server/                  # Serverpod 4.2 backend, synced .spy.yaml models & migrations
│   ├── config/generator.yaml         # Registers serverpod_offline_sync (nickname: offline_sync)
│   ├── lib/src/models/               # lab_node, docker_service, ip_allocation, maintenance_log
│   ├── migrations/                   # PostgreSQL schema & sync table migrations
│   └── test/integration/             # Endpoint & CRDT model/cascade integration tests
├── rack_pod_client/                  # Generated Dart client & client-side SQLite migrations
└── rack_pod_flutter/                 # Flutter Web application
    ├── lib/
    │   ├── controllers/              # RackController interface & InMemoryRackController
    │   ├── models/                   # UI domain models & telemetry structs
    │   ├── screens/                  # RackShell workspace & SignInScreen (Email OTP)
    │   ├── services/                 # RackEngine, RackSyncService, UTF-8 BOM CsvExporter
    │   ├── theme/                    # RackColors & RackTheme dark-mode NOC design system
    │   └── widgets/                  # Overview, Docker Matrix, IPAM, Maintenance, Inspector, Modals
    ├── test/                         # RackEngine unit tests & Flutter Web widget/layout tests
    └── web/                          # Pre-bundled sqlite3.wasm & db_worker.js
```

---

## Local Setup & Run Commands

### 1. Start PostgreSQL & Redis via Docker
```bash
cd rack_pod_server
docker compose up --build --detach
```

### 2. Generate Protocol & Sync Code
```bash
cd rack_pod_server
serverpod generate
```

### 3. Apply Database Migrations & Boot the Server
```bash
cd rack_pod_server
dart run bin/main.dart --apply-migrations
```
*(In local development mode, email OTP verification codes are printed directly to the server console.)*

### 4. Launch Flutter Web in Chrome
```bash
cd rack_pod_flutter
flutter run -d chrome
```

---

## Verification Commands

```bash
# Backend static analysis & integration tests (uses embedded test PostgreSQL)
cd rack_pod_server
dart analyze
dart test

# Client static analysis
cd ../rack_pod_client
dart analyze

# Flutter Web static analysis, unit tests & widget tests
cd ../rack_pod_flutter
flutter analyze
flutter test
```
