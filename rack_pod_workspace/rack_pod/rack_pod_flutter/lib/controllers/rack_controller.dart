import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/rack_models.dart';
import '../services/rack_engine.dart';

/// Clean controller contract for RackPod's workspace UI.
///
/// Implementations can be backed by in-memory state (for local UI/tests) or
/// Serverpod's offline-sync SQLite + PostgreSQL engine ([RackSyncService]).
abstract class RackController extends ChangeNotifier {
  SyncStatus get syncStatus;
  DateTime? get lastSyncedAt;

  List<LabNode> get nodes;
  List<DockerService> get dockerServices;
  List<IpAllocation> get ipAllocations;
  List<MaintenanceLog> get maintenanceLogs;

  List<String> get availableSubnets;
  String get searchQuery;
  NodeStatus? get statusFilter;
  String? get selectedNodeId;
  LabNode? get selectedNode;

  ClusterTelemetry get telemetry;
  List<PortCollision> get portCollisions;
  Set<String> get collidingServiceIds;

  List<LabNode> get filteredNodes;
  List<DockerService> get filteredDockerServices;

  LabNode? nodeById(String id);
  List<DockerService> dockerServicesForNode(String nodeId);
  int activeContainerCountForNode(String nodeId);
  List<MaintenanceLog> maintenanceLogsForNode(String nodeId);
  List<MaintenanceLog> filteredMaintenanceLogs({
    String? nodeId,
    MaintenanceLogType? logType,
  });
  List<IpAllocation> allocationsForSubnet(String subnetCidr);
  double subnetUtilization(String subnetCidr);
  int usableHostCount(String subnetCidr);
  String? suggestNextFreeIp(String subnetCidr);

  String exportCsv();

  Future<void> triggerSync();
  void setSearchQuery(String query);
  void setStatusFilter(NodeStatus? status);
  void selectNode(String? nodeId);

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
  });

  Future<void> updateNode(LabNode updated);
  Future<void> updateNodeStatus(String nodeId, NodeStatus status);
  Future<void> deleteNode(String nodeId);

  Future<DockerService> addDockerService({
    required String nodeId,
    required String serviceName,
    required String containerImage,
    required int hostPort,
    required int containerPort,
    required PortProtocol protocol,
    required ServiceStatus status,
    String? composePath,
  });

  Future<void> updateDockerServiceStatus(
    String serviceId,
    ServiceStatus status,
  );
  Future<void> deleteDockerService(String serviceId);

  Future<IpAllocation> reserveIp({
    required String subnetCidr,
    required String ipAddress,
    String? nodeId,
    required IpAllocationType allocationType,
    required String label,
  });

  Future<void> releaseIp(String allocationId);

  Future<MaintenanceLog> addMaintenanceLog({
    required String nodeId,
    required MaintenanceLogType logType,
    required int downtimeMinutes,
    required String actor,
    required String details,
    DateTime? timestamp,
  });
}

/// Convenience IPv4 parsing helper delegating to [RackEngine.ipv4ToInt].
int? parseIpv4(String ip) => RackEngine.ipv4ToInt(ip);

/// Shared query, filtering, telemetry, IPAM, and CSV export logic for
/// [RackController] implementations.
abstract class RackControllerBase extends RackController {
  String _searchQuery = '';
  NodeStatus? _statusFilter;
  String? _selectedNodeId;

  @override
  String get searchQuery => _searchQuery;

  @override
  NodeStatus? get statusFilter => _statusFilter;

  @override
  String? get selectedNodeId => _selectedNodeId;

  @override
  LabNode? get selectedNode =>
      _selectedNodeId == null ? null : nodeById(_selectedNodeId!);

  @override
  List<String> get availableSubnets {
    const defaults = ['192.168.1.0/24', '10.0.10.0/24'];
    final extras = <String>{
      for (final node in nodes) node.subnetCidr,
      for (final ip in ipAllocations) ip.subnetCidr,
    }..removeAll(defaults);
    final extraList = extras.toList()..sort();
    return [...defaults, ...extraList];
  }

  @override
  ClusterTelemetry get telemetry =>
      RackEngine.computeClusterStats(nodes).toTelemetry();

  @override
  List<PortCollision> get portCollisions =>
      RackEngine.groupPortCollisions(dockerServices);

  @override
  Set<String> get collidingServiceIds =>
      RackEngine.findPortConflicts(dockerServices);

  @override
  LabNode? nodeById(String id) {
    for (final node in nodes) {
      if (node.id == id) return node;
    }
    return null;
  }

  @override
  List<DockerService> dockerServicesForNode(String nodeId) {
    return dockerServices.where((s) => s.nodeId == nodeId).toList()
      ..sort((a, b) => a.hostPort.compareTo(b.hostPort));
  }

  @override
  int activeContainerCountForNode(String nodeId) {
    return dockerServices
        .where(
          (s) =>
              s.nodeId == nodeId &&
              (s.status == ServiceStatus.running ||
                  s.status == ServiceStatus.restarting),
        )
        .length;
  }

  @override
  List<MaintenanceLog> maintenanceLogsForNode(String nodeId) {
    return maintenanceLogs.where((m) => m.nodeId == nodeId).toList();
  }

  bool _matchesQuery(String haystacks) {
    final q = _searchQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    return haystacks.toLowerCase().contains(q);
  }

  @override
  List<LabNode> get filteredNodes {
    final q = _searchQuery.trim().toLowerCase();
    return nodes.where((node) {
      if (_statusFilter != null && node.status != _statusFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      final services = dockerServicesForNode(node.id);
      final serviceHit = services.any(
        (s) =>
            s.serviceName.toLowerCase().contains(q) ||
            s.containerImage.toLowerCase().contains(q) ||
            s.hostPort.toString().contains(q),
      );
      return node.assetCode.toLowerCase().contains(q) ||
          node.hostname.toLowerCase().contains(q) ||
          node.ipAddress.toLowerCase().contains(q) ||
          node.osName.toLowerCase().contains(q) ||
          node.cpuSpecs.toLowerCase().contains(q) ||
          node.nodeType.label.toLowerCase().contains(q) ||
          serviceHit;
    }).toList();
  }

  @override
  List<DockerService> get filteredDockerServices {
    return dockerServices.where((svc) {
      final host = nodeById(svc.nodeId);
      if (_statusFilter != null &&
          host != null &&
          host.status != _statusFilter) {
        return false;
      }
      return _matchesQuery(
        '${host?.hostname ?? ''} ${host?.assetCode ?? ''} ${host?.ipAddress ?? ''} '
        '${svc.serviceName} ${svc.containerImage} ${svc.hostPort} '
        '${svc.containerPort} ${svc.protocol.label} ${svc.composePath ?? ''}',
      );
    }).toList()..sort((a, b) {
      final nodeCmp = (nodeById(a.nodeId)?.hostname ?? '').compareTo(
        nodeById(b.nodeId)?.hostname ?? '',
      );
      if (nodeCmp != 0) return nodeCmp;
      return a.hostPort.compareTo(b.hostPort);
    });
  }

  @override
  List<MaintenanceLog> filteredMaintenanceLogs({
    String? nodeId,
    MaintenanceLogType? logType,
  }) {
    return maintenanceLogs.where((log) {
      if (nodeId != null && log.nodeId != nodeId) return false;
      if (logType != null && log.logType != logType) return false;
      final host = nodeById(log.nodeId);
      if (_statusFilter != null &&
          host != null &&
          host.status != _statusFilter) {
        return false;
      }
      return _matchesQuery(
        '${host?.hostname ?? ''} ${host?.ipAddress ?? ''} ${host?.osName ?? ''} '
        '${log.logType.label} ${log.actor} ${log.details}',
      );
    }).toList();
  }

  @override
  List<IpAllocation> allocationsForSubnet(String subnetCidr) {
    return ipAllocations.where((ip) {
        if (ip.subnetCidr != subnetCidr) return false;
        final host = ip.nodeId == null ? null : nodeById(ip.nodeId!);
        if (_statusFilter != null &&
            host != null &&
            host.status != _statusFilter) {
          return false;
        }
        return _matchesQuery(
          '${ip.ipAddress} ${ip.label} ${ip.allocationType.label} '
          '${host?.hostname ?? ''} ${host?.osName ?? ''}',
        );
      }).toList()
      ..sort((a, b) => RackEngine.compareIpv4(a.ipAddress, b.ipAddress));
  }

  @override
  int usableHostCount(String subnetCidr) =>
      RackEngine.usableHostCount(subnetCidr);

  @override
  double subnetUtilization(String subnetCidr) {
    final used = ipAllocations
        .where((ip) => ip.subnetCidr == subnetCidr)
        .map((ip) => ip.ipAddress)
        .toSet()
        .length;
    final usable = usableHostCount(subnetCidr);
    return (used / usable).clamp(0.0, 1.0);
  }

  @override
  String? suggestNextFreeIp(String subnetCidr) {
    final used = <String>{
      for (final alloc in ipAllocations)
        if (alloc.subnetCidr == subnetCidr) alloc.ipAddress,
      for (final node in nodes)
        if (node.subnetCidr == subnetCidr) node.ipAddress,
    };
    return RackEngine.suggestNextAvailableIp(subnetCidr, used);
  }

  String _csvEscape(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  @override
  String exportCsv() {
    final buf = StringBuffer('\uFEFF');
    buf.writeln(
      'assetCode,hostname,nodeType,ipAddress,macAddress,subnetCidr,'
      'osName,cpuSpecs,ramGb,storageGb,powerWatts,status,'
      'activeServicesCount,updatedAt',
    );
    for (final n in filteredNodes) {
      buf.writeln(
        [
          n.assetCode,
          n.hostname,
          n.nodeType.wireValue,
          n.ipAddress,
          n.macAddress ?? '',
          n.subnetCidr,
          n.osName,
          n.cpuSpecs,
          '${n.ramGb}',
          '${n.storageGb}',
          '${n.powerWatts}',
          n.status.wireValue,
          '${activeContainerCountForNode(n.id)}',
          n.updatedAt.toIso8601String(),
        ].map(_csvEscape).join(','),
      );
    }
    return buf.toString();
  }

  @override
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  @override
  void setStatusFilter(NodeStatus? status) {
    if (_statusFilter == status) return;
    _statusFilter = status;
    notifyListeners();
  }

  @override
  void selectNode(String? nodeId) {
    if (_selectedNodeId == nodeId) return;
    _selectedNodeId = nodeId;
    notifyListeners();
  }

  @protected
  void clearSelectionIfDeleted(String nodeId) {
    if (_selectedNodeId == nodeId) {
      _selectedNodeId = null;
    }
  }
}

/// In-memory [RackController] seeded with realistic Home-Lab telemetry.
class InMemoryRackController extends RackControllerBase {
  InMemoryRackController({bool seedDemoData = true}) {
    if (seedDemoData) {
      _seed();
    }
  }

  SyncStatus _syncStatus = SyncStatus.synced;
  DateTime? _lastSyncedAt = DateTime.now().subtract(const Duration(minutes: 2));

  final List<LabNode> _nodes = [];
  final List<DockerService> _dockerServices = [];
  final List<IpAllocation> _ipAllocations = [];
  final List<MaintenanceLog> _maintenanceLogs = [];

  int _idCounter = 100;

  String _nextId(String prefix) => '$prefix-${++_idCounter}';

  @override
  SyncStatus get syncStatus => _syncStatus;

  @override
  DateTime? get lastSyncedAt => _lastSyncedAt;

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

  @override
  Future<void> triggerSync() async {
    if (_syncStatus == SyncStatus.syncing) return;
    _syncStatus = SyncStatus.syncing;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 550));
    _syncStatus = SyncStatus.synced;
    _lastSyncedAt = DateTime.now();
    notifyListeners();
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
    final now = DateTime.now();
    final node = LabNode(
      id: _nextId('node'),
      assetCode: assetCode.trim().toUpperCase(),
      hostname: hostname.trim(),
      nodeType: nodeType,
      ipAddress: ipAddress.trim(),
      macAddress: macAddress?.trim().isEmpty == true
          ? null
          : macAddress?.trim(),
      subnetCidr: subnetCidr.trim(),
      osName: osName.trim(),
      cpuSpecs: cpuSpecs.trim(),
      ramGb: ramGb,
      storageGb: storageGb,
      powerWatts: powerWatts,
      status: status,
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      updatedAt: now,
    );
    _nodes.add(node);

    final alreadyAllocated = _ipAllocations.any(
      (a) => a.subnetCidr == node.subnetCidr && a.ipAddress == node.ipAddress,
    );
    if (!alreadyAllocated) {
      _ipAllocations.add(
        IpAllocation(
          id: _nextId('ip'),
          subnetCidr: node.subnetCidr,
          ipAddress: node.ipAddress,
          nodeId: node.id,
          allocationType: nodeType == NodeType.router
              ? IpAllocationType.gateway
              : IpAllocationType.staticIp,
          label: node.hostname,
          updatedAt: now,
        ),
      );
    }

    notifyListeners();
    return node;
  }

  @override
  Future<void> updateNode(LabNode updated) async {
    final idx = _nodes.indexWhere((n) => n.id == updated.id);
    if (idx == -1) return;
    final now = DateTime.now();
    _nodes[idx] = updated.copyWith(updatedAt: now);
    final allocIdx = _ipAllocations.indexWhere((a) => a.nodeId == updated.id);
    if (allocIdx != -1) {
      _ipAllocations[allocIdx] = _ipAllocations[allocIdx].copyWith(
        subnetCidr: updated.subnetCidr,
        ipAddress: updated.ipAddress,
        label: updated.hostname,
        updatedAt: now,
      );
    }
    notifyListeners();
  }

  @override
  Future<void> updateNodeStatus(String nodeId, NodeStatus status) async {
    final node = nodeById(nodeId);
    if (node == null) return;
    await updateNode(node.copyWith(status: status));
  }

  @override
  Future<void> deleteNode(String nodeId) async {
    _nodes.removeWhere((n) => n.id == nodeId);
    _dockerServices.removeWhere((s) => s.nodeId == nodeId);
    _maintenanceLogs.removeWhere((m) => m.nodeId == nodeId);
    for (var i = 0; i < _ipAllocations.length; i++) {
      if (_ipAllocations[i].nodeId == nodeId) {
        _ipAllocations[i] = _ipAllocations[i].copyWith(clearNodeId: true);
      }
    }
    clearSelectionIfDeleted(nodeId);
    notifyListeners();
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
    final svc = DockerService(
      id: _nextId('svc'),
      nodeId: nodeId,
      serviceName: serviceName.trim(),
      containerImage: containerImage.trim(),
      hostPort: hostPort,
      containerPort: containerPort,
      protocol: protocol,
      status: status,
      composePath: composePath?.trim().isEmpty == true
          ? null
          : composePath?.trim(),
      updatedAt: DateTime.now(),
    );
    _dockerServices.add(svc);
    notifyListeners();
    return svc;
  }

  @override
  Future<void> updateDockerServiceStatus(
    String serviceId,
    ServiceStatus status,
  ) async {
    final idx = _dockerServices.indexWhere((s) => s.id == serviceId);
    if (idx == -1) return;
    _dockerServices[idx] = _dockerServices[idx].copyWith(
      status: status,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
  }

  @override
  Future<void> deleteDockerService(String serviceId) async {
    _dockerServices.removeWhere((s) => s.id == serviceId);
    notifyListeners();
  }

  @override
  Future<IpAllocation> reserveIp({
    required String subnetCidr,
    required String ipAddress,
    String? nodeId,
    required IpAllocationType allocationType,
    required String label,
  }) async {
    final alloc = IpAllocation(
      id: _nextId('ip'),
      subnetCidr: subnetCidr.trim(),
      ipAddress: ipAddress.trim(),
      nodeId: nodeId,
      allocationType: allocationType,
      label: label.trim(),
      updatedAt: DateTime.now(),
    );
    _ipAllocations.add(alloc);
    notifyListeners();
    return alloc;
  }

  @override
  Future<void> releaseIp(String allocationId) async {
    _ipAllocations.removeWhere((a) => a.id == allocationId);
    notifyListeners();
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
    final log = MaintenanceLog(
      id: _nextId('log'),
      nodeId: nodeId,
      logType: logType,
      timestamp: timestamp ?? DateTime.now(),
      downtimeMinutes: downtimeMinutes,
      actor: actor.trim(),
      details: details.trim(),
    );
    _maintenanceLogs.add(log);
    notifyListeners();
    return log;
  }

  void _seed() {
    final now = DateTime.now();

    _nodes.addAll([
      LabNode(
        id: 'node-01',
        assetCode: 'NODE-01',
        hostname: 'pve-core-01',
        nodeType: NodeType.bareMetal,
        ipAddress: '192.168.1.10',
        macAddress: 'A8:A1:59:24:11:02',
        subnetCidr: '192.168.1.0/24',
        osName: 'Proxmox VE 8.3',
        cpuSpecs: 'AMD EPYC 7313P (16C/32T)',
        ramGb: 128,
        storageGb: 4000,
        powerWatts: 135,
        status: NodeStatus.online,
        notes: 'Primary hypervisor in 12U rack bay 1. Dual 10GbE SFP+ trunk.',
        updatedAt: now.subtract(const Duration(minutes: 15)),
      ),
      LabNode(
        id: 'node-02',
        assetCode: 'NODE-02',
        hostname: 'docker-prod-vm',
        nodeType: NodeType.vm,
        ipAddress: '192.168.1.20',
        macAddress: 'BC:24:11:8E:04:19',
        subnetCidr: '192.168.1.0/24',
        osName: 'Debian 12.8 Bookworm',
        cpuSpecs: '8 vCPU (EPYC Pass-through)',
        ramGb: 32,
        storageGb: 512,
        powerWatts: 22,
        status: NodeStatus.online,
        notes: 'Hosts reverse proxy, monitoring stack, and internal tools.',
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      LabNode(
        id: 'node-03',
        assetCode: 'NODE-03',
        hostname: 'truenas-vault',
        nodeType: NodeType.nas,
        ipAddress: '192.168.1.30',
        macAddress: '0C:C4:7A:91:3C:80',
        subnetCidr: '192.168.1.0/24',
        osName: 'TrueNAS SCALE 24.10',
        cpuSpecs: 'Intel Xeon E-2386G (6C/12T)',
        ramGb: 64,
        storageGb: 32000,
        powerWatts: 98,
        status: NodeStatus.online,
        notes: '6x 8TB ZFS RAIDZ2 pool + dual NVMe L2ARC cache.',
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      LabNode(
        id: 'node-04',
        assetCode: 'NODE-04',
        hostname: 'opnsense-gw',
        nodeType: NodeType.router,
        ipAddress: '192.168.1.1',
        macAddress: '00:90:0B:6D:4F:10',
        subnetCidr: '192.168.1.0/24',
        osName: 'OPNsense 24.7',
        cpuSpecs: 'Intel N100 (4C/4T)',
        ramGb: 16,
        storageGb: 256,
        powerWatts: 14,
        status: NodeStatus.online,
        notes: 'Edge firewall, WireGuard endpoint, and VLAN 10 router.',
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
      LabNode(
        id: 'node-05',
        assetCode: 'NODE-05',
        hostname: 'pi5-dns-ha',
        nodeType: NodeType.sbc,
        ipAddress: '192.168.1.53',
        macAddress: 'D8:3A:DD:A1:20:44',
        subnetCidr: '192.168.1.0/24',
        osName: 'Raspberry Pi OS Lite',
        cpuSpecs: 'ARM Cortex-A76 (4C)',
        ramGb: 8,
        storageGb: 128,
        powerWatts: 6,
        status: NodeStatus.maintenance,
        notes: 'PoE+ HAT active. Undergoing AdGuard Home v0.107 rule sync.',
        updatedAt: now.subtract(const Duration(minutes: 42)),
      ),
      LabNode(
        id: 'node-06',
        assetCode: 'NODE-06',
        hostname: 'gpu-runner-01',
        nodeType: NodeType.bareMetal,
        ipAddress: '10.0.10.15',
        macAddress: '70:85:C2:55:9E:11',
        subnetCidr: '10.0.10.0/24',
        osName: 'Ubuntu 24.04.1 LTS',
        cpuSpecs: 'Ryzen 9 7900 + RTX 4090',
        ramGb: 64,
        storageGb: 2000,
        powerWatts: 0,
        status: NodeStatus.offline,
        notes: 'Powered off via WoL when local LLM inference idle.',
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ]);

    _dockerServices.addAll([
      DockerService(
        id: 'svc-01',
        nodeId: 'node-02',
        serviceName: 'traefik-edge',
        containerImage: 'traefik:v3.2',
        hostPort: 443,
        containerPort: 443,
        protocol: PortProtocol.tcp,
        status: ServiceStatus.running,
        composePath: '/opt/stacks/ingress/compose.yaml',
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      DockerService(
        id: 'svc-02',
        nodeId: 'node-02',
        serviceName: 'grafana-noc',
        containerImage: 'grafana/grafana:11.3.0',
        hostPort: 3000,
        containerPort: 3000,
        protocol: PortProtocol.tcp,
        status: ServiceStatus.running,
        composePath: '/opt/stacks/observability/compose.yaml',
        updatedAt: now.subtract(const Duration(hours: 4)),
      ),
      DockerService(
        id: 'svc-03',
        nodeId: 'node-02',
        serviceName: 'prometheus-tsdb',
        containerImage: 'prom/prometheus:v2.55.1',
        hostPort: 9090,
        containerPort: 9090,
        protocol: PortProtocol.tcp,
        status: ServiceStatus.running,
        composePath: '/opt/stacks/observability/compose.yaml',
        updatedAt: now.subtract(const Duration(hours: 4)),
      ),
      DockerService(
        id: 'svc-04',
        nodeId: 'node-01',
        serviceName: 'portainer-agent',
        containerImage: 'portainer/portainer-ce:2.21.4',
        hostPort: 8080,
        containerPort: 9000,
        protocol: PortProtocol.tcp,
        status: ServiceStatus.running,
        composePath: '/srv/docker/portainer/compose.yaml',
        updatedAt: now.subtract(const Duration(minutes: 50)),
      ),
      DockerService(
        id: 'svc-05',
        nodeId: 'node-01',
        serviceName: 'code-server-ide',
        containerImage: 'lscr.io/linuxserver/code-server:latest',
        hostPort: 8080,
        containerPort: 8443,
        protocol: PortProtocol.tcp,
        status: ServiceStatus.degraded,
        composePath: '/srv/docker/devtools/compose.yaml',
        updatedAt: now.subtract(const Duration(minutes: 12)),
      ),
      DockerService(
        id: 'svc-06',
        nodeId: 'node-03',
        serviceName: 'restic-rest-server',
        containerImage: 'restic/rest-server:0.13.0',
        hostPort: 8000,
        containerPort: 8000,
        protocol: PortProtocol.tcp,
        status: ServiceStatus.running,
        composePath: '/mnt/tank/apps/restic/compose.yaml',
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      DockerService(
        id: 'svc-07',
        nodeId: 'node-05',
        serviceName: 'adguard-home',
        containerImage: 'adguard/adguardhome:v0.107.55',
        hostPort: 53,
        containerPort: 53,
        protocol: PortProtocol.udp,
        status: ServiceStatus.restarting,
        composePath: '/home/ops/dns/compose.yaml',
        updatedAt: now.subtract(const Duration(minutes: 20)),
      ),
    ]);

    _ipAllocations.addAll([
      IpAllocation(
        id: 'ip-01',
        subnetCidr: '192.168.1.0/24',
        ipAddress: '192.168.1.1',
        nodeId: 'node-04',
        allocationType: IpAllocationType.gateway,
        label: 'opnsense-gw (LAN Gateway)',
        updatedAt: now.subtract(const Duration(days: 12)),
      ),
      IpAllocation(
        id: 'ip-02',
        subnetCidr: '192.168.1.0/24',
        ipAddress: '192.168.1.2',
        allocationType: IpAllocationType.vip,
        label: 'Keepalived Ingress VIP',
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      IpAllocation(
        id: 'ip-03',
        subnetCidr: '192.168.1.0/24',
        ipAddress: '192.168.1.10',
        nodeId: 'node-01',
        allocationType: IpAllocationType.staticIp,
        label: 'pve-core-01',
        updatedAt: now.subtract(const Duration(days: 9)),
      ),
      IpAllocation(
        id: 'ip-04',
        subnetCidr: '192.168.1.0/24',
        ipAddress: '192.168.1.20',
        nodeId: 'node-02',
        allocationType: IpAllocationType.staticIp,
        label: 'docker-prod-vm',
        updatedAt: now.subtract(const Duration(days: 7)),
      ),
      IpAllocation(
        id: 'ip-05',
        subnetCidr: '192.168.1.0/24',
        ipAddress: '192.168.1.30',
        nodeId: 'node-03',
        allocationType: IpAllocationType.staticIp,
        label: 'truenas-vault',
        updatedAt: now.subtract(const Duration(days: 7)),
      ),
      IpAllocation(
        id: 'ip-06',
        subnetCidr: '192.168.1.0/24',
        ipAddress: '192.168.1.53',
        nodeId: 'node-05',
        allocationType: IpAllocationType.dhcpReserved,
        label: 'pi5-dns-ha',
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      IpAllocation(
        id: 'ip-07',
        subnetCidr: '10.0.10.0/24',
        ipAddress: '10.0.10.1',
        nodeId: 'node-04',
        allocationType: IpAllocationType.gateway,
        label: 'VLAN 10 Compute Gateway',
        updatedAt: now.subtract(const Duration(days: 10)),
      ),
      IpAllocation(
        id: 'ip-08',
        subnetCidr: '10.0.10.0/24',
        ipAddress: '10.0.10.15',
        nodeId: 'node-06',
        allocationType: IpAllocationType.staticIp,
        label: 'gpu-runner-01',
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
    ]);

    _maintenanceLogs.addAll([
      MaintenanceLog(
        id: 'log-01',
        nodeId: 'node-05',
        logType: MaintenanceLogType.osUpgrade,
        timestamp: now.subtract(const Duration(minutes: 40)),
        downtimeMinutes: 4,
        actor: 'somnath',
        details: 'Upgraded AdGuard Home container and pinned kernel 6.6 LTS.',
      ),
      MaintenanceLog(
        id: 'log-02',
        nodeId: 'node-01',
        logType: MaintenanceLogType.incident,
        timestamp: now.subtract(const Duration(minutes: 15)),
        downtimeMinutes: 0,
        actor: 'watchtower',
        details:
            'Detected host port 8080/tcp collision between portainer-agent and code-server-ide.',
      ),
      MaintenanceLog(
        id: 'log-03',
        nodeId: 'node-03',
        logType: MaintenanceLogType.backup,
        timestamp: now.subtract(const Duration(hours: 6)),
        downtimeMinutes: 0,
        actor: 'zfs-auto-snapshot',
        details:
            'Completed weekly ZFS scrub (0 errors) and replicated /tank/vm-disks off-site.',
      ),
      MaintenanceLog(
        id: 'log-04',
        nodeId: 'node-04',
        logType: MaintenanceLogType.firmware,
        timestamp: now.subtract(const Duration(days: 2)),
        downtimeMinutes: 3,
        actor: 'somnath',
        details: 'Flashed Intel i226-V NIC NVM and applied OPNsense 24.7.9.',
      ),
      MaintenanceLog(
        id: 'log-05',
        nodeId: 'node-01',
        logType: MaintenanceLogType.hardwareSwap,
        timestamp: now.subtract(const Duration(days: 6)),
        downtimeMinutes: 28,
        actor: 'somnath',
        details:
            'Replaced failed Micron 32GB ECC RDIMM in slot B2; memtest86+ passed 4 passes.',
      ),
    ]);
  }
}
