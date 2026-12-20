import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rack_pod_client/rack_pod_client.dart' as sp;
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart';

import '../controllers/rack_controller.dart';
import '../models/rack_models.dart';

/// Local-first SQLite CRDT [RackController] backed by Serverpod 4.2's
/// `serverpod_offline_sync` engine.
///
/// All reads/writes execute against the local SQLite database via
/// [OfflineSyncDatabaseSession] with immediate optimistic UI updates, while
/// `syncOnce` and `syncContinuously` replicate changes when the backend is up.
class RackSyncService extends RackControllerBase {
  RackSyncService({
    required this.client,
    this.databasePath = 'rack_pod_vault.db',
  });

  final sp.Client client;
  final String databasePath;

  OfflineSyncDatabaseSession? _session;
  OfflineSyncSubscription? _syncSubscription;
  Timer? _reconnectTimer;

  final List<StreamSubscription<dynamic>> _watchSubscriptions = [];

  SyncStatus _syncStatus = SyncStatus.offline;
  DateTime? _lastSyncedAt;
  String? _lastSyncError;
  bool _initialized = false;
  bool _disposed = false;

  List<LabNode> _nodes = [];
  List<DockerService> _dockerServices = [];
  List<IpAllocation> _ipAllocations = [];
  List<MaintenanceLog> _maintenanceLogs = [];

  @override
  SyncStatus get syncStatus => _syncStatus;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

  String? get lastSyncError => _lastSyncError;

  @override
  List<LabNode> get nodes => List.unmodifiable(_nodes);

  @override
  List<DockerService> get dockerServices => List.unmodifiable(_dockerServices);

  @override
  List<IpAllocation> get ipAllocations => List.unmodifiable(_ipAllocations);

  @override
  List<MaintenanceLog> get maintenanceLogs {
    final sorted = List<MaintenanceLog>.of(_maintenanceLogs)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return List.unmodifiable(sorted);
  }

  /// Opens the local SQLite CRDT session, seeds first-run demo records if the
  /// vault is empty, attaches reactive watch streams, and starts CRDT sync.
  Future<void> initialize() async {
    if (_initialized || _disposed) return;
    _initialized = true;

    final authUserId = client.auth.authInfo?.authUserId;
    final session = await client.createSyncSession(
      databasePath,
      isDebugMode: kDebugMode,
      persistentUserId: authUserId,
    );
    if (_disposed) {
      await session.close();
      return;
    }
    _session = session;

    final counts = await Future.wait([
      sp.LabNode.db.count(session),
      sp.IpAllocation.db.count(session),
      sp.MaintenanceLog.db.count(session),
    ]);
    if (counts[0] == 0 && counts[1] == 0 && counts[2] == 0) {
      await _seedDemoVault(session);
    }

    await _reloadAll(session);
    _attachWatchers(session);
    unawaited(triggerSync());
  }

  Future<void> _reloadAll(OfflineSyncDatabaseSession session) async {
    final results = await Future.wait([
      sp.LabNode.db.find(session, orderBy: (t) => t.assetCode),
      sp.DockerService.db.find(session, orderBy: (t) => t.hostPort),
      sp.IpAllocation.db.find(session, orderBy: (t) => t.ipAddress),
      sp.MaintenanceLog.db.find(
        session,
        orderBy: (t) => t.timestamp,
      ),
    ]);
    if (_disposed) return;
    _nodes = (results[0] as List<sp.LabNode>).map(_toUiNode).toList();
    _dockerServices = (results[1] as List<sp.DockerService>)
        .map(_toUiService)
        .toList();
    _ipAllocations = (results[2] as List<sp.IpAllocation>)
        .map(_toUiAllocation)
        .toList();
    _maintenanceLogs = (results[3] as List<sp.MaintenanceLog>)
        .map(_toUiLog)
        .toList();
    notifyListeners();
  }

  void _attachWatchers(OfflineSyncDatabaseSession session) {
    _watchSubscriptions.add(
      sp.LabNode.db.watch(session, orderBy: (t) => t.assetCode).listen((rows) {
        if (_disposed) return;
        _nodes = rows.map(_toUiNode).toList();
        notifyListeners();
      }),
    );
    _watchSubscriptions.add(
      sp.DockerService.db.watch(session, orderBy: (t) => t.hostPort).listen((
        rows,
      ) {
        if (_disposed) return;
        _dockerServices = rows.map(_toUiService).toList();
        notifyListeners();
      }),
    );
    _watchSubscriptions.add(
      sp.IpAllocation.db.watch(session, orderBy: (t) => t.ipAddress).listen((
        rows,
      ) {
        if (_disposed) return;
        _ipAllocations = rows.map(_toUiAllocation).toList();
        notifyListeners();
      }),
    );
    _watchSubscriptions.add(
      sp.MaintenanceLog.db.watch(session, orderBy: (t) => t.timestamp).listen((
        rows,
      ) {
        if (_disposed) return;
        _maintenanceLogs = rows.map(_toUiLog).toList();
        notifyListeners();
      }),
    );
  }

  void _handleMergeSuccess(OfflineSyncMergeEvent event) {
    if (_disposed) return;
    _lastSyncedAt = DateTime.now();
    _syncStatus = SyncStatus.synced;
    _lastSyncError = null;
    notifyListeners();
  }

  @override
  Future<void> triggerSync() async {
    final session = _session;
    if (session == null || _disposed) return;
    if (!client.auth.isAuthenticated) {
      _syncStatus = SyncStatus.offline;
      _lastSyncError = 'Not authenticated';
      notifyListeners();
      return;
    }
    if (_syncStatus == SyncStatus.syncing) return;

    _reconnectTimer?.cancel();
    _syncStatus = SyncStatus.syncing;
    _lastSyncError = null;
    notifyListeners();

    try {
      await _syncSubscription?.cancel();
      _syncSubscription = null;

      await client.offlineSync.syncOnce(
        session,
        onMergeSuccess: _handleMergeSuccess,
      );
      if (_disposed) return;

      final subscription = client.offlineSync.syncContinuously(
        session,
        onMergeSuccess: _handleMergeSuccess,
      );
      _syncSubscription = subscription;
      _syncStatus = SyncStatus.synced;
      _lastSyncedAt = DateTime.now();
      notifyListeners();

      unawaited(
        subscription.done.then(
          (_) {
            if (_disposed) return;
            debugPrint(
              '[RackSyncService] Continuous sync stream closed by server.',
            );
            _syncStatus = SyncStatus.offline;
            notifyListeners();
            _scheduleReconnect();
          },
          onError: (Object error, StackTrace stackTrace) {
            if (_disposed) return;
            debugPrint(
              '[RackSyncService] Continuous CRDT sync error: $error\n$stackTrace',
            );
            _lastSyncError = error.toString();
            _syncStatus = SyncStatus.offline;
            notifyListeners();
            _scheduleReconnect();
          },
        ),
      );
    } catch (error, stackTrace) {
      if (_disposed) return;
      debugPrint('[RackSyncService] Sync failed: $error\n$stackTrace');
      _lastSyncError = error.toString();
      _syncStatus = SyncStatus.offline;
      notifyListeners();
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed || !client.auth.isAuthenticated) return;
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 6), () {
      if (!_disposed && client.auth.isAuthenticated) {
        unawaited(triggerSync());
      }
    });
  }

  @override
  Future<LabNode> addNode({
    required String assetCode,
    required String hostname,
    required NodeType nodeType,
    required String ipAddress,
    String? macAddress,
    required String subnetCidr,
    required String osName,
    required String cpuSpecs,
    required int ramGb,
    required int storageGb,
    required int powerWatts,
    required NodeStatus status,
    String? notes,
  }) async {
    final session = _requireSession();
    final now = DateTime.now().toUtc();
    final nodeUuid = const sp.Uuid().v7obj();
    final cleanCode = assetCode.trim().toUpperCase();
    final cleanHost = hostname.trim();
    final cleanIp = ipAddress.trim();
    final cleanSubnet = subnetCidr.trim();
    final cleanMac = macAddress?.trim().isEmpty == true
        ? null
        : macAddress?.trim();
    final cleanNotes = notes?.trim().isEmpty == true ? null : notes?.trim();

    final uiNode = LabNode(
      id: nodeUuid.uuid,
      assetCode: cleanCode,
      hostname: cleanHost,
      nodeType: nodeType,
      ipAddress: cleanIp,
      macAddress: cleanMac,
      subnetCidr: cleanSubnet,
      osName: osName.trim(),
      cpuSpecs: cpuSpecs.trim(),
      ramGb: ramGb,
      storageGb: storageGb,
      powerWatts: powerWatts,
      status: status,
      notes: cleanNotes,
      updatedAt: now,
    );

    // Optimistic UI update
    _nodes = [..._nodes, uiNode];
    final existingAllocIdx = _ipAllocations.indexWhere(
      (a) => a.subnetCidr == cleanSubnet && a.ipAddress == cleanIp,
    );
    sp.UuidValue? newAllocUuid;
    if (existingAllocIdx == -1) {
      newAllocUuid = const sp.Uuid().v7obj();
      _ipAllocations = [
        ..._ipAllocations,
        IpAllocation(
          id: newAllocUuid.uuid,
          subnetCidr: cleanSubnet,
          ipAddress: cleanIp,
          nodeId: uiNode.id,
          allocationType: nodeType == NodeType.router
              ? IpAllocationType.gateway
              : IpAllocationType.staticIp,
          label: cleanHost,
          updatedAt: now,
        ),
      ];
    } else {
      _ipAllocations = [
        for (var i = 0; i < _ipAllocations.length; i++)
          if (i == existingAllocIdx)
            _ipAllocations[i].copyWith(
              nodeId: uiNode.id,
              label: cleanHost,
              updatedAt: now,
            )
          else
            _ipAllocations[i],
      ];
    }
    notifyListeners();

    await session.db.transaction((tx) async {
      await sp.LabNode.db.insertRow(
        session,
        sp.LabNode(
          id: nodeUuid,
          assetCode: cleanCode,
          hostname: cleanHost,
          nodeType: nodeType.wireValue,
          ipAddress: cleanIp,
          macAddress: cleanMac,
          subnetCidr: cleanSubnet,
          osName: uiNode.osName,
          cpuSpecs: uiNode.cpuSpecs,
          ramGb: ramGb,
          storageGb: storageGb,
          powerWatts: powerWatts,
          status: status.wireValue,
          notes: cleanNotes,
          updatedAt: now,
        ),
        transaction: tx,
      );

      final existingAlloc = await sp.IpAllocation.db.findFirstRow(
        session,
        where: (t) =>
            t.subnetCidr.equals(cleanSubnet) & t.ipAddress.equals(cleanIp),
        transaction: tx,
      );
      if (existingAlloc == null) {
        await sp.IpAllocation.db.insertRow(
          session,
          sp.IpAllocation(
            id: newAllocUuid ?? const sp.Uuid().v7obj(),
            subnetCidr: cleanSubnet,
            ipAddress: cleanIp,
            nodeId: nodeUuid,
            allocationType: nodeType == NodeType.router
                ? IpAllocationType.gateway.wireValue
                : IpAllocationType.staticIp.wireValue,
            label: cleanHost,
            updatedAt: now,
          ),
          transaction: tx,
        );
      } else {
        await sp.IpAllocation.db.updateRow(
          session,
          existingAlloc.copyWith(
            nodeId: nodeUuid,
            label: cleanHost,
            updatedAt: now,
          ),
          columns: (t) => [t.nodeId, t.label, t.updatedAt],
          transaction: tx,
        );
      }
    });

    return uiNode;
  }

  @override
  Future<void> updateNode(LabNode updated) async {
    final session = _requireSession();
    final now = DateTime.now().toUtc();
    final previous = nodeById(updated.id);
    final stamped = updated.copyWith(updatedAt: now);

    // Optimistic UI update + IP allocation sync
    _nodes = [
      for (final n in _nodes)
        if (n.id == updated.id) stamped else n,
    ];
    final linkedIdx = _ipAllocations.indexWhere((a) => a.nodeId == updated.id);
    if (linkedIdx != -1) {
      _ipAllocations = [
        for (var i = 0; i < _ipAllocations.length; i++)
          if (i == linkedIdx)
            _ipAllocations[i].copyWith(
              subnetCidr: stamped.subnetCidr,
              ipAddress: stamped.ipAddress,
              label: stamped.hostname,
              updatedAt: now,
            )
          else
            _ipAllocations[i],
      ];
    }
    notifyListeners();

    final nodeUuid = sp.UuidValue.fromString(updated.id);
    await session.db.transaction((tx) async {
      final row = sp.LabNode(
        id: nodeUuid,
        assetCode: stamped.assetCode,
        hostname: stamped.hostname,
        nodeType: stamped.nodeType.wireValue,
        ipAddress: stamped.ipAddress,
        macAddress: stamped.macAddress,
        subnetCidr: stamped.subnetCidr,
        osName: stamped.osName,
        cpuSpecs: stamped.cpuSpecs,
        ramGb: stamped.ramGb,
        storageGb: stamped.storageGb,
        powerWatts: stamped.powerWatts,
        status: stamped.status.wireValue,
        notes: stamped.notes,
        updatedAt: now,
      );

      await sp.LabNode.db.updateRow(
        session,
        row,
        columns: (t) => [
          if (previous == null || previous.assetCode != stamped.assetCode)
            t.assetCode,
          if (previous == null || previous.hostname != stamped.hostname)
            t.hostname,
          if (previous == null || previous.nodeType != stamped.nodeType)
            t.nodeType,
          if (previous == null || previous.ipAddress != stamped.ipAddress)
            t.ipAddress,
          if (previous == null || previous.macAddress != stamped.macAddress)
            t.macAddress,
          if (previous == null || previous.subnetCidr != stamped.subnetCidr)
            t.subnetCidr,
          if (previous == null || previous.osName != stamped.osName) t.osName,
          if (previous == null || previous.cpuSpecs != stamped.cpuSpecs)
            t.cpuSpecs,
          if (previous == null || previous.ramGb != stamped.ramGb) t.ramGb,
          if (previous == null || previous.storageGb != stamped.storageGb)
            t.storageGb,
          if (previous == null || previous.powerWatts != stamped.powerWatts)
            t.powerWatts,
          if (previous == null || previous.status != stamped.status) t.status,
          if (previous == null || previous.notes != stamped.notes) t.notes,
          t.updatedAt,
        ],
        transaction: tx,
      );

      final linkedAlloc = await sp.IpAllocation.db.findFirstRow(
        session,
        where: (t) => t.nodeId.equals(nodeUuid),
        transaction: tx,
      );
      if (linkedAlloc != null) {
        await sp.IpAllocation.db.updateRow(
          session,
          linkedAlloc.copyWith(
            subnetCidr: stamped.subnetCidr,
            ipAddress: stamped.ipAddress,
            label: stamped.hostname,
            updatedAt: now,
          ),
          columns: (t) => [t.subnetCidr, t.ipAddress, t.label, t.updatedAt],
          transaction: tx,
        );
      } else {
        await sp.IpAllocation.db.insertRow(
          session,
          sp.IpAllocation(
            id: const sp.Uuid().v7obj(),
            subnetCidr: stamped.subnetCidr,
            ipAddress: stamped.ipAddress,
            nodeId: nodeUuid,
            allocationType: stamped.nodeType == NodeType.router
                ? IpAllocationType.gateway.wireValue
                : IpAllocationType.staticIp.wireValue,
            label: stamped.hostname,
            updatedAt: now,
          ),
          transaction: tx,
        );
      }
    });
  }

  @override
  Future<void> updateNodeStatus(String nodeId, NodeStatus status) async {
    final session = _requireSession();
    final now = DateTime.now().toUtc();
    _nodes = [
      for (final n in _nodes)
        if (n.id == nodeId) n.copyWith(status: status, updatedAt: now) else n,
    ];
    notifyListeners();

    await sp.LabNode.db.updateById(
      session,
      sp.UuidValue.fromString(nodeId),
      columnValues: (t) => [
        t.status(status.wireValue),
        t.updatedAt(now),
      ],
    );
  }

  @override
  Future<void> deleteNode(String nodeId) async {
    final session = _requireSession();
    _nodes = _nodes.where((n) => n.id != nodeId).toList();
    _dockerServices = _dockerServices.where((s) => s.nodeId != nodeId).toList();
    _ipAllocations = _ipAllocations.where((a) => a.nodeId != nodeId).toList();
    _maintenanceLogs = _maintenanceLogs
        .where((m) => m.nodeId != nodeId)
        .toList();
    clearSelectionIfDeleted(nodeId);
    notifyListeners();

    await sp.LabNode.db.deleteWhere(
      session,
      where: (t) => t.id.equals(sp.UuidValue.fromString(nodeId)),
    );
  }

  @override
  Future<DockerService> addDockerService({
    required String nodeId,
    required String serviceName,
    required String containerImage,
    required int hostPort,
    required int containerPort,
    required PortProtocol protocol,
    required ServiceStatus status,
    String? composePath,
  }) async {
    final session = _requireSession();
    final now = DateTime.now().toUtc();
    final svcUuid = const sp.Uuid().v7obj();
    final cleanCompose = composePath?.trim().isEmpty == true
        ? null
        : composePath?.trim();

    final uiSvc = DockerService(
      id: svcUuid.uuid,
      nodeId: nodeId,
      serviceName: serviceName.trim(),
      containerImage: containerImage.trim(),
      hostPort: hostPort,
      containerPort: containerPort,
      protocol: protocol,
      status: status,
      composePath: cleanCompose,
      updatedAt: now,
    );

    _dockerServices = [..._dockerServices, uiSvc];
    notifyListeners();

    await sp.DockerService.db.insertRow(
      session,
      sp.DockerService(
        id: svcUuid,
        nodeId: sp.UuidValue.fromString(nodeId),
        serviceName: uiSvc.serviceName,
        containerImage: uiSvc.containerImage,
        hostPort: hostPort,
        containerPort: containerPort,
        protocol: protocol.wireValue,
        status: status.wireValue,
        composePath: cleanCompose,
        updatedAt: now,
      ),
    );
    return uiSvc;
  }

  @override
  Future<void> updateDockerServiceStatus(
    String serviceId,
    ServiceStatus status,
  ) async {
    final session = _requireSession();
    final now = DateTime.now().toUtc();
    _dockerServices = [
      for (final s in _dockerServices)
        if (s.id == serviceId)
          s.copyWith(status: status, updatedAt: now)
        else
          s,
    ];
    notifyListeners();

    await sp.DockerService.db.updateById(
      session,
      sp.UuidValue.fromString(serviceId),
      columnValues: (t) => [
        t.status(status.wireValue),
        t.updatedAt(now),
      ],
    );
  }

  @override
  Future<void> deleteDockerService(String serviceId) async {
    final session = _requireSession();
    _dockerServices = _dockerServices.where((s) => s.id != serviceId).toList();
    notifyListeners();

    await sp.DockerService.db.deleteWhere(
      session,
      where: (t) => t.id.equals(sp.UuidValue.fromString(serviceId)),
    );
  }

  @override
  Future<IpAllocation> reserveIp({
    required String subnetCidr,
    required String ipAddress,
    String? nodeId,
    required IpAllocationType allocationType,
    required String label,
  }) async {
    final session = _requireSession();
    final now = DateTime.now().toUtc();
    final ipUuid = const sp.Uuid().v7obj();

    final uiAlloc = IpAllocation(
      id: ipUuid.uuid,
      subnetCidr: subnetCidr.trim(),
      ipAddress: ipAddress.trim(),
      nodeId: nodeId,
      allocationType: allocationType,
      label: label.trim(),
      updatedAt: now,
    );

    _ipAllocations = [..._ipAllocations, uiAlloc];
    notifyListeners();

    await sp.IpAllocation.db.insertRow(
      session,
      sp.IpAllocation(
        id: ipUuid,
        subnetCidr: uiAlloc.subnetCidr,
        ipAddress: uiAlloc.ipAddress,
        nodeId: nodeId == null ? null : sp.UuidValue.fromString(nodeId),
        allocationType: allocationType.wireValue,
        label: uiAlloc.label,
        updatedAt: now,
      ),
    );
    return uiAlloc;
  }

  @override
  Future<void> releaseIp(String allocationId) async {
    final session = _requireSession();
    _ipAllocations = _ipAllocations.where((a) => a.id != allocationId).toList();
    notifyListeners();

    await sp.IpAllocation.db.deleteWhere(
      session,
      where: (t) => t.id.equals(sp.UuidValue.fromString(allocationId)),
    );
  }

  @override
  Future<MaintenanceLog> addMaintenanceLog({
    required String nodeId,
    required MaintenanceLogType logType,
    required int downtimeMinutes,
    required String actor,
    required String details,
    DateTime? timestamp,
  }) async {
    final session = _requireSession();
    final ts = (timestamp ?? DateTime.now()).toUtc();
    final logUuid = const sp.Uuid().v7obj();

    final uiLog = MaintenanceLog(
      id: logUuid.uuid,
      nodeId: nodeId,
      logType: logType,
      timestamp: ts,
      downtimeMinutes: downtimeMinutes,
      actor: actor.trim(),
      details: details.trim(),
    );

    _maintenanceLogs = [uiLog, ..._maintenanceLogs];
    notifyListeners();

    await sp.MaintenanceLog.db.insertRow(
      session,
      sp.MaintenanceLog(
        id: logUuid,
        nodeId: sp.UuidValue.fromString(nodeId),
        logType: logType.wireValue,
        timestamp: ts,
        downtimeMinutes: downtimeMinutes,
        actor: uiLog.actor,
        details: uiLog.details,
      ),
    );
    return uiLog;
  }

  OfflineSyncDatabaseSession _requireSession() {
    final session = _session;
    if (session == null) {
      throw StateError('RackSyncService has not been initialized.');
    }
    return session;
  }

  Future<void> _seedDemoVault(OfflineSyncDatabaseSession session) async {
    final now = DateTime.now().toUtc();
    const uuid = sp.Uuid();

    final pveId = uuid.v7obj();
    final kaliId = uuid.v7obj();
    final rpiId = uuid.v7obj();
    final nasId = uuid.v7obj();

    await session.db.transaction((tx) async {
      await sp.LabNode.db.insert(session, [
        sp.LabNode(
          id: pveId,
          assetCode: 'NODE-01',
          hostname: 'pve-host-01',
          nodeType: NodeType.bareMetal.wireValue,
          ipAddress: '192.168.1.10',
          macAddress: 'A8:A1:59:24:11:02',
          subnetCidr: '192.168.1.0/24',
          osName: 'Proxmox VE 8.3',
          cpuSpecs: 'AMD EPYC 7313P (16C/32T)',
          ramGb: 128,
          storageGb: 4000,
          powerWatts: 135,
          status: NodeStatus.online.wireValue,
          notes: 'Primary Proxmox hypervisor in 12U rack bay 1.',
          updatedAt: now.subtract(const Duration(minutes: 25)),
        ),
        sp.LabNode(
          id: kaliId,
          assetCode: 'NODE-02',
          hostname: 'kali-sec-vm',
          nodeType: NodeType.vm.wireValue,
          ipAddress: '192.168.1.20',
          macAddress: 'BC:24:11:8E:04:19',
          subnetCidr: '192.168.1.0/24',
          osName: 'Kali Linux 2024.4',
          cpuSpecs: '4 vCPU (EPYC Pass-through)',
          ramGb: 16,
          storageGb: 256,
          powerWatts: 18,
          status: NodeStatus.online.wireValue,
          notes: 'Security tooling, Grafana NOC, and Redis sandbox.',
          updatedAt: now.subtract(const Duration(hours: 1)),
        ),
        sp.LabNode(
          id: rpiId,
          assetCode: 'NODE-03',
          hostname: 'rpi5-edge-01',
          nodeType: NodeType.sbc.wireValue,
          ipAddress: '192.168.1.30',
          macAddress: 'D8:3A:DD:A1:20:44',
          subnetCidr: '192.168.1.0/24',
          osName: 'Raspberry Pi OS Lite',
          cpuSpecs: 'ARM Cortex-A76 (4C)',
          ramGb: 8,
          storageGb: 128,
          powerWatts: 7,
          status: NodeStatus.maintenance.wireValue,
          notes: 'Edge ingress & reverse proxy PoE+ node.',
          updatedAt: now.subtract(const Duration(minutes: 45)),
        ),
        sp.LabNode(
          id: nasId,
          assetCode: 'NODE-04',
          hostname: 'truenas-vault',
          nodeType: NodeType.nas.wireValue,
          ipAddress: '192.168.1.40',
          macAddress: '0C:C4:7A:91:3C:80',
          subnetCidr: '192.168.1.0/24',
          osName: 'TrueNAS SCALE 24.10',
          cpuSpecs: 'Intel Xeon E-2386G (6C/12T)',
          ramGb: 64,
          storageGb: 32000,
          powerWatts: 98,
          status: NodeStatus.online.wireValue,
          notes: '6x 8TB ZFS RAIDZ2 array + dual NVMe L2ARC cache.',
          updatedAt: now.subtract(const Duration(hours: 3)),
        ),
      ], transaction: tx);

      await sp.DockerService.db.insert(session, [
        sp.DockerService(
          id: uuid.v7obj(),
          nodeId: pveId,
          serviceName: 'postgres-meta',
          containerImage: 'postgres:16-alpine',
          hostPort: 8090,
          containerPort: 5432,
          protocol: PortProtocol.tcp.wireValue,
          status: ServiceStatus.running.wireValue,
          composePath: '/srv/docker/postgres/compose.yaml',
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
        sp.DockerService(
          id: uuid.v7obj(),
          nodeId: pveId,
          serviceName: 'portainer-ce',
          containerImage: 'portainer/portainer-ce:2.21.4',
          hostPort: 9443,
          containerPort: 9443,
          protocol: PortProtocol.tcp.wireValue,
          status: ServiceStatus.running.wireValue,
          composePath: '/srv/docker/portainer/compose.yaml',
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
        sp.DockerService(
          id: uuid.v7obj(),
          nodeId: kaliId,
          serviceName: 'grafana-noc',
          containerImage: 'grafana/grafana:11.3.0',
          hostPort: 3000,
          containerPort: 3000,
          protocol: PortProtocol.tcp.wireValue,
          status: ServiceStatus.running.wireValue,
          composePath: '/opt/stacks/observability/compose.yaml',
          updatedAt: now.subtract(const Duration(hours: 4)),
        ),
        sp.DockerService(
          id: uuid.v7obj(),
          nodeId: kaliId,
          serviceName: 'redis-cache',
          containerImage: 'redis:7.4-alpine',
          hostPort: 6379,
          containerPort: 6379,
          protocol: PortProtocol.tcp.wireValue,
          status: ServiceStatus.running.wireValue,
          composePath: '/opt/stacks/cache/compose.yaml',
          updatedAt: now.subtract(const Duration(hours: 4)),
        ),
        sp.DockerService(
          id: uuid.v7obj(),
          nodeId: rpiId,
          serviceName: 'nginx-proxy',
          containerImage: 'nginx:1.27-alpine',
          hostPort: 80,
          containerPort: 80,
          protocol: PortProtocol.tcp.wireValue,
          status: ServiceStatus.restarting.wireValue,
          composePath: '/home/ops/proxy/compose.yaml',
          updatedAt: now.subtract(const Duration(minutes: 20)),
        ),
        sp.DockerService(
          id: uuid.v7obj(),
          nodeId: nasId,
          serviceName: 'restic-backup',
          containerImage: 'restic/rest-server:0.13.0',
          hostPort: 8000,
          containerPort: 8000,
          protocol: PortProtocol.tcp.wireValue,
          status: ServiceStatus.running.wireValue,
          composePath: '/mnt/tank/apps/restic/compose.yaml',
          updatedAt: now.subtract(const Duration(days: 1)),
        ),
      ], transaction: tx);

      await sp.IpAllocation.db.insert(session, [
        sp.IpAllocation(
          id: uuid.v7obj(),
          subnetCidr: '192.168.1.0/24',
          ipAddress: '192.168.1.1',
          allocationType: IpAllocationType.gateway.wireValue,
          label: 'Edge LAN Gateway',
          updatedAt: now.subtract(const Duration(days: 10)),
        ),
        sp.IpAllocation(
          id: uuid.v7obj(),
          subnetCidr: '192.168.1.0/24',
          ipAddress: '192.168.1.10',
          nodeId: pveId,
          allocationType: IpAllocationType.staticIp.wireValue,
          label: 'pve-host-01',
          updatedAt: now.subtract(const Duration(days: 7)),
        ),
        sp.IpAllocation(
          id: uuid.v7obj(),
          subnetCidr: '192.168.1.0/24',
          ipAddress: '192.168.1.20',
          nodeId: kaliId,
          allocationType: IpAllocationType.staticIp.wireValue,
          label: 'kali-sec-vm',
          updatedAt: now.subtract(const Duration(days: 5)),
        ),
        sp.IpAllocation(
          id: uuid.v7obj(),
          subnetCidr: '192.168.1.0/24',
          ipAddress: '192.168.1.30',
          nodeId: rpiId,
          allocationType: IpAllocationType.dhcpReserved.wireValue,
          label: 'rpi5-edge-01',
          updatedAt: now.subtract(const Duration(days: 3)),
        ),
        sp.IpAllocation(
          id: uuid.v7obj(),
          subnetCidr: '192.168.1.0/24',
          ipAddress: '192.168.1.40',
          nodeId: nasId,
          allocationType: IpAllocationType.staticIp.wireValue,
          label: 'truenas-vault',
          updatedAt: now.subtract(const Duration(days: 6)),
        ),
      ], transaction: tx);

      await sp.MaintenanceLog.db.insert(session, [
        sp.MaintenanceLog(
          id: uuid.v7obj(),
          nodeId: rpiId,
          logType: MaintenanceLogType.osUpgrade.wireValue,
          timestamp: now.subtract(const Duration(minutes: 40)),
          downtimeMinutes: 4,
          actor: 'somnath',
          details:
              'Applied Debian Bookworm security patches and reloaded nginx.',
        ),
        sp.MaintenanceLog(
          id: uuid.v7obj(),
          nodeId: nasId,
          logType: MaintenanceLogType.backup.wireValue,
          timestamp: now.subtract(const Duration(hours: 6)),
          downtimeMinutes: 0,
          actor: 'zfs-auto-snapshot',
          details: 'Completed weekly ZFS pool scrub with 0 checksum errors.',
        ),
        sp.MaintenanceLog(
          id: uuid.v7obj(),
          nodeId: pveId,
          logType: MaintenanceLogType.hardwareSwap.wireValue,
          timestamp: now.subtract(const Duration(days: 3)),
          downtimeMinutes: 22,
          actor: 'somnath',
          details:
              'Installed Micron 32GB ECC RDIMM in slot B2; memtest passed.',
        ),
        sp.MaintenanceLog(
          id: uuid.v7obj(),
          nodeId: kaliId,
          logType: MaintenanceLogType.firmware.wireValue,
          timestamp: now.subtract(const Duration(days: 5)),
          downtimeMinutes: 2,
          actor: 'somnath',
          details:
              'Updated QEMU virtio-net driver and Grafana 11.3.0 container.',
        ),
      ], transaction: tx);
    });
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _reconnectTimer?.cancel();
    for (final sub in _watchSubscriptions) {
      unawaited(sub.cancel());
    }
    _watchSubscriptions.clear();
    final syncSub = _syncSubscription;
    final session = _session;
    unawaited(() async {
      await syncSub?.cancel();
      await session?.close();
    }());
    super.dispose();
  }
}

LabNode _toUiNode(sp.LabNode row) {
  return LabNode(
    id: row.id!.uuid,
    assetCode: row.assetCode,
    hostname: row.hostname,
    nodeType: _parseNodeType(row.nodeType),
    ipAddress: row.ipAddress,
    macAddress: row.macAddress,
    subnetCidr: row.subnetCidr,
    osName: row.osName,
    cpuSpecs: row.cpuSpecs,
    ramGb: row.ramGb,
    storageGb: row.storageGb,
    powerWatts: row.powerWatts,
    status: _parseNodeStatus(row.status),
    notes: row.notes,
    updatedAt: row.updatedAt.toLocal(),
  );
}

DockerService _toUiService(sp.DockerService row) {
  return DockerService(
    id: row.id!.uuid,
    nodeId: row.nodeId.uuid,
    serviceName: row.serviceName,
    containerImage: row.containerImage,
    hostPort: row.hostPort,
    containerPort: row.containerPort,
    protocol: _parseProtocol(row.protocol),
    status: _parseServiceStatus(row.status),
    composePath: row.composePath,
    updatedAt: row.updatedAt.toLocal(),
  );
}

IpAllocation _toUiAllocation(sp.IpAllocation row) {
  return IpAllocation(
    id: row.id!.uuid,
    subnetCidr: row.subnetCidr,
    ipAddress: row.ipAddress,
    nodeId: row.nodeId?.uuid,
    allocationType: _parseAllocationType(row.allocationType),
    label: row.label,
    updatedAt: row.updatedAt.toLocal(),
  );
}

MaintenanceLog _toUiLog(sp.MaintenanceLog row) {
  return MaintenanceLog(
    id: row.id!.uuid,
    nodeId: row.nodeId.uuid,
    logType: _parseLogType(row.logType),
    timestamp: row.timestamp.toLocal(),
    downtimeMinutes: row.downtimeMinutes,
    actor: row.actor,
    details: row.details,
  );
}

NodeType _parseNodeType(String wire) => NodeType.values.firstWhere(
  (v) => v.wireValue == wire,
  orElse: () => NodeType.bareMetal,
);

NodeStatus _parseNodeStatus(String wire) => NodeStatus.values.firstWhere(
  (v) => v.wireValue == wire,
  orElse: () => NodeStatus.online,
);

PortProtocol _parseProtocol(String wire) => PortProtocol.values.firstWhere(
  (v) => v.wireValue == wire,
  orElse: () => PortProtocol.tcp,
);

ServiceStatus _parseServiceStatus(String wire) =>
    ServiceStatus.values.firstWhere(
      (v) => v.wireValue == wire,
      orElse: () => ServiceStatus.running,
    );

IpAllocationType _parseAllocationType(String wire) =>
    IpAllocationType.values.firstWhere(
      (v) => v.wireValue == wire,
      orElse: () => IpAllocationType.staticIp,
    );

MaintenanceLogType _parseLogType(String wire) =>
    MaintenanceLogType.values.firstWhere(
      (v) => v.wireValue == wire,
      orElse: () => MaintenanceLogType.osUpgrade,
    );
