import '../models/rack_models.dart';

/// Pure-Dart IPAM, port-conflict detection, and cluster telemetry engine.
///
/// Shared by both [RackSyncService] (SQLite CRDT-backed) and
/// [InMemoryRackController] (in-memory/test controller).
abstract final class RackEngine {
  /// Returns true if [ip] is a valid dotted-quad IPv4 address.
  static bool isValidIpv4(String ip) => ipv4ToInt(ip) != null;

  /// Parses an IPv4 address into an unsigned 32-bit integer for numeric
  /// comparison and CIDR math, or returns `null` if [ip] is invalid.
  static int? ipv4ToInt(String ip) {
    final parts = ip.trim().split('.');
    if (parts.length != 4) return null;
    var value = 0;
    for (final part in parts) {
      if (part.isEmpty) return null;
      final octet = int.tryParse(part);
      if (octet == null || octet < 0 || octet > 255) return null;
      value = (value << 8) | octet;
    }
    return value;
  }

  /// Formats an unsigned 32-bit integer into dotted-quad IPv4 notation.
  static String intToIpv4(int value) {
    return '${(value >> 24) & 0xFF}.'
        '${(value >> 16) & 0xFF}.'
        '${(value >> 8) & 0xFF}.'
        '${value & 0xFF}';
  }

  /// Numerically compares two IPv4 addresses (so `.2` sorts before `.10`),
  /// falling back to lexical comparison if either string is non-IPv4.
  static int compareIpv4(String a, String b) {
    final intA = ipv4ToInt(a);
    final intB = ipv4ToInt(b);
    if (intA != null && intB != null) {
      return intA.compareTo(intB);
    }
    return a.compareTo(b);
  }

  static ({int network, int prefix, int total})? _parseCidr(String cidr) {
    final parts = cidr.trim().split('/');
    if (parts.length != 2) return null;
    final ipInt = ipv4ToInt(parts[0]);
    final prefix = int.tryParse(parts[1]);
    if (ipInt == null || prefix == null || prefix < 8 || prefix > 30) {
      return null;
    }
    final mask = (0xFFFFFFFF << (32 - prefix)) & 0xFFFFFFFF;
    final network = ipInt & mask;
    final total = 1 << (32 - prefix);
    return (network: network, prefix: prefix, total: total);
  }

  /// Returns true if [ip] belongs to the IPv4 [cidr] block.
  static bool isIpInCidr(String ip, String cidr) {
    final parsed = _parseCidr(cidr);
    final ipInt = ipv4ToInt(ip);
    if (parsed == null || ipInt == null) return false;
    final mask = (0xFFFFFFFF << (32 - parsed.prefix)) & 0xFFFFFFFF;
    return (ipInt & mask) == parsed.network;
  }

  /// Returns the number of usable host addresses in [cidr].
  static int usableHostCount(String cidr) {
    final parsed = _parseCidr(cidr);
    if (parsed == null) return 254;
    return (parsed.total - 2).clamp(1, 65534);
  }

  /// Returns the lowest usable IPv4 address in [cidr] not present in [usedIps],
  /// skipping network and broadcast addresses.
  static String? suggestNextAvailableIp(String cidr, Set<String> usedIps) {
    final parsed = _parseCidr(cidr);
    if (parsed == null) return null;

    final usedInts = <int>{};
    for (final ip in usedIps) {
      final parsedIp = ipv4ToInt(ip);
      if (parsedIp != null) usedInts.add(parsedIp);
    }

    final firstUsable = parsed.network + 1;
    final lastUsable = parsed.network + parsed.total - 2;
    final searchLimit = (lastUsable - firstUsable) > 4096
        ? firstUsable + 4096
        : lastUsable;

    for (var candidate = firstUsable; candidate <= searchLimit; candidate++) {
      if (!usedInts.contains(candidate)) {
        return intToIpv4(candidate);
      }
    }
    return null;
  }

  /// Returns the set of [DockerService.id] values sharing the same
  /// `(nodeId, hostPort, protocol)` tuple.
  static Set<String> findPortConflicts(List<DockerService> services) {
    final collidingIds = <String>{};
    for (final collision in groupPortCollisions(services)) {
      for (final svc in collision.services) {
        collidingIds.add(svc.id);
      }
    }
    return collidingIds;
  }

  /// Groups colliding [DockerService] bindings by `(nodeId, hostPort, protocol)`.
  static List<PortCollision> groupPortCollisions(List<DockerService> services) {
    final buckets = <(String, int, PortProtocol), List<DockerService>>{};
    for (final svc in services) {
      final key = (svc.nodeId, svc.hostPort, svc.protocol);
      buckets.putIfAbsent(key, () => []).add(svc);
    }
    final collisions = <PortCollision>[];
    for (final entry in buckets.entries) {
      if (entry.value.length > 1) {
        collisions.add(
          PortCollision(
            nodeId: entry.key.$1,
            hostPort: entry.key.$2,
            protocol: entry.key.$3,
            services: List.unmodifiable(entry.value),
          ),
        );
      }
    }
    collisions.sort((a, b) => a.hostPort.compareTo(b.hostPort));
    return collisions;
  }

  /// Aggregates cluster node counts, capacity, and estimated power draw.
  static ClusterStats computeClusterStats(List<LabNode> nodes) {
    var online = 0;
    var maintenance = 0;
    var offline = 0;
    var ramGb = 0;
    var storageGb = 0;
    var watts = 0;

    for (final node in nodes) {
      if (node.status == NodeStatus.decommissioned) continue;
      switch (node.status) {
        case NodeStatus.online:
          online++;
          watts += node.powerWatts;
        case NodeStatus.maintenance:
          maintenance++;
          watts += node.powerWatts;
        case NodeStatus.offline:
          offline++;
        case NodeStatus.decommissioned:
          break;
      }
      ramGb += node.ramGb;
      storageGb += node.storageGb;
    }

    return ClusterStats(
      onlineCount: online,
      maintenanceCount: maintenance,
      offlineCount: offline,
      totalNodes: online + maintenance + offline,
      totalRamGb: ramGb,
      totalStorageGb: storageGb,
      totalWatts: watts,
    );
  }
}

/// Top-level convenience wrappers matching the RackPod engine API.
bool isValidIpv4(String ip) => RackEngine.isValidIpv4(ip);
int? ipv4ToInt(String ip) => RackEngine.ipv4ToInt(ip);
bool isIpInCidr(String ip, String cidr) => RackEngine.isIpInCidr(ip, cidr);
String? suggestNextAvailableIp(String cidr, Set<String> usedIps) =>
    RackEngine.suggestNextAvailableIp(cidr, usedIps);
Set<String> findPortConflicts(List<DockerService> services) =>
    RackEngine.findPortConflicts(services);
ClusterStats computeClusterStats(List<LabNode> nodes) =>
    RackEngine.computeClusterStats(nodes);

/// Detailed cluster capacity and power draw snapshot.
class ClusterStats {
  const ClusterStats({
    required this.onlineCount,
    required this.maintenanceCount,
    required this.offlineCount,
    required this.totalNodes,
    required this.totalRamGb,
    required this.totalStorageGb,
    required this.totalWatts,
  });

  final int onlineCount;
  final int maintenanceCount;
  final int offlineCount;
  final int totalNodes;
  final int totalRamGb;
  final int totalStorageGb;
  final int totalWatts;

  double get totalStorageTb => totalStorageGb / 1000.0;
  double get estimatedMonthlyKwh => (totalWatts * 24 * 30) / 1000.0;

  ClusterTelemetry toTelemetry() => ClusterTelemetry(
    onlineNodes: onlineCount,
    totalNodes: totalNodes,
    totalRamGb: totalRamGb,
    totalStorageTb: totalStorageTb,
    totalPowerWatts: totalWatts,
  );
}
