/// Domain models and enums for RackPod's frontend state and controllers.
///
/// Designed to map cleanly to Serverpod offline-sync models while keeping the
/// UI decoupled from transport-layer types.
library;

enum RackTab {
  rackOverview('Rack Overview'),
  dockerPorts('Docker Port Matrix'),
  ipam('IPAM Subnet Map'),
  maintenance('Maintenance Ledger');

  const RackTab(this.label);
  final String label;
}

enum SyncStatus {
  offline('Offline'),
  syncing('Syncing'),
  synced('Synced');

  const SyncStatus(this.label);
  final String label;
}

enum NodeType {
  bareMetal('bare_metal', 'Bare Metal'),
  vm('vm', 'VM'),
  sbc('sbc', 'SBC'),
  nas('nas', 'NAS'),
  router('router', 'Router');

  const NodeType(this.wireValue, this.label);
  final String wireValue;
  final String label;
}

enum NodeStatus {
  online('online', 'Online'),
  maintenance('maintenance', 'Maintenance'),
  offline('offline', 'Offline'),
  decommissioned('decommissioned', 'Decommissioned');

  const NodeStatus(this.wireValue, this.label);
  final String wireValue;
  final String label;
}

enum PortProtocol {
  tcp('tcp', 'TCP'),
  udp('udp', 'UDP');

  const PortProtocol(this.wireValue, this.label);
  final String wireValue;
  final String label;
}

enum ServiceStatus {
  running('running', 'Running'),
  stopped('stopped', 'Stopped'),
  restarting('restarting', 'Restarting'),
  degraded('degraded', 'Degraded');

  const ServiceStatus(this.wireValue, this.label);
  final String wireValue;
  final String label;
}

enum IpAllocationType {
  gateway('gateway', 'Gateway'),
  staticIp('static', 'Static'),
  dhcpReserved('dhcp_reserved', 'DHCP Reserved'),
  vip('vip', 'VIP');

  const IpAllocationType(this.wireValue, this.label);
  final String wireValue;
  final String label;
}

enum MaintenanceLogType {
  osUpgrade('os_upgrade', 'OS Upgrade'),
  hardwareSwap('hardware_swap', 'Hardware Swap'),
  backup('backup', 'Backup'),
  incident('incident', 'Incident'),
  firmware('firmware', 'Firmware');

  const MaintenanceLogType(this.wireValue, this.label);
  final String wireValue;
  final String label;
}

class LabNode {
  const LabNode({
    required this.id,
    required this.assetCode,
    required this.hostname,
    required this.nodeType,
    required this.ipAddress,
    this.macAddress,
    this.subnetCidr = '192.168.1.0/24',
    required this.osName,
    required this.cpuSpecs,
    required this.ramGb,
    required this.storageGb,
    this.powerWatts = 0,
    required this.status,
    this.notes,
    required this.updatedAt,
  });

  final String id;
  final String assetCode;
  final String hostname;
  final NodeType nodeType;
  final String ipAddress;
  final String? macAddress;
  final String subnetCidr;
  final String osName;
  final String cpuSpecs;
  final int ramGb;
  final int storageGb;
  final int powerWatts;
  final NodeStatus status;
  final String? notes;
  final DateTime updatedAt;

  LabNode copyWith({
    String? id,
    String? assetCode,
    String? hostname,
    NodeType? nodeType,
    String? ipAddress,
    String? macAddress,
    bool clearMacAddress = false,
    String? subnetCidr,
    String? osName,
    String? cpuSpecs,
    int? ramGb,
    int? storageGb,
    int? powerWatts,
    NodeStatus? status,
    String? notes,
    bool clearNotes = false,
    DateTime? updatedAt,
  }) {
    return LabNode(
      id: id ?? this.id,
      assetCode: assetCode ?? this.assetCode,
      hostname: hostname ?? this.hostname,
      nodeType: nodeType ?? this.nodeType,
      ipAddress: ipAddress ?? this.ipAddress,
      macAddress: clearMacAddress ? null : (macAddress ?? this.macAddress),
      subnetCidr: subnetCidr ?? this.subnetCidr,
      osName: osName ?? this.osName,
      cpuSpecs: cpuSpecs ?? this.cpuSpecs,
      ramGb: ramGb ?? this.ramGb,
      storageGb: storageGb ?? this.storageGb,
      powerWatts: powerWatts ?? this.powerWatts,
      status: status ?? this.status,
      notes: clearNotes ? null : (notes ?? this.notes),
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class DockerService {
  const DockerService({
    required this.id,
    required this.nodeId,
    required this.serviceName,
    required this.containerImage,
    required this.hostPort,
    required this.containerPort,
    this.protocol = PortProtocol.tcp,
    required this.status,
    this.composePath,
    required this.updatedAt,
  });

  final String id;
  final String nodeId;
  final String serviceName;
  final String containerImage;
  final int hostPort;
  final int containerPort;
  final PortProtocol protocol;
  final ServiceStatus status;
  final String? composePath;
  final DateTime updatedAt;

  DockerService copyWith({
    String? id,
    String? nodeId,
    String? serviceName,
    String? containerImage,
    int? hostPort,
    int? containerPort,
    PortProtocol? protocol,
    ServiceStatus? status,
    String? composePath,
    DateTime? updatedAt,
  }) {
    return DockerService(
      id: id ?? this.id,
      nodeId: nodeId ?? this.nodeId,
      serviceName: serviceName ?? this.serviceName,
      containerImage: containerImage ?? this.containerImage,
      hostPort: hostPort ?? this.hostPort,
      containerPort: containerPort ?? this.containerPort,
      protocol: protocol ?? this.protocol,
      status: status ?? this.status,
      composePath: composePath ?? this.composePath,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class IpAllocation {
  const IpAllocation({
    required this.id,
    required this.subnetCidr,
    required this.ipAddress,
    this.nodeId,
    required this.allocationType,
    required this.label,
    required this.updatedAt,
  });

  final String id;
  final String subnetCidr;
  final String ipAddress;
  final String? nodeId;
  final IpAllocationType allocationType;
  final String label;
  final DateTime updatedAt;

  IpAllocation copyWith({
    String? id,
    String? subnetCidr,
    String? ipAddress,
    String? nodeId,
    bool clearNodeId = false,
    IpAllocationType? allocationType,
    String? label,
    DateTime? updatedAt,
  }) {
    return IpAllocation(
      id: id ?? this.id,
      subnetCidr: subnetCidr ?? this.subnetCidr,
      ipAddress: ipAddress ?? this.ipAddress,
      nodeId: clearNodeId ? null : (nodeId ?? this.nodeId),
      allocationType: allocationType ?? this.allocationType,
      label: label ?? this.label,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class MaintenanceLog {
  const MaintenanceLog({
    required this.id,
    required this.nodeId,
    required this.logType,
    required this.timestamp,
    this.downtimeMinutes = 0,
    required this.actor,
    required this.details,
  });

  final String id;
  final String nodeId;
  final MaintenanceLogType logType;
  final DateTime timestamp;
  final int downtimeMinutes;
  final String actor;
  final String details;
}

class PortCollision {
  const PortCollision({
    required this.nodeId,
    required this.hostPort,
    required this.protocol,
    required this.services,
  });

  final String nodeId;
  final int hostPort;
  final PortProtocol protocol;
  final List<DockerService> services;
}

class ClusterTelemetry {
  const ClusterTelemetry({
    required this.onlineNodes,
    required this.totalNodes,
    required this.totalRamGb,
    required this.totalStorageTb,
    required this.totalPowerWatts,
  });

  final int onlineNodes;
  final int totalNodes;
  final int totalRamGb;
  final double totalStorageTb;
  final int totalPowerWatts;

  double get estimatedMonthlyKwh => (totalPowerWatts * 24 * 30) / 1000.0;
}
