import 'package:flutter_test/flutter_test.dart';
import 'package:rack_pod/models/rack_models.dart';
import 'package:rack_pod/services/rack_engine.dart';

void main() {
  group('IPv4 & CIDR Utilities', () {
    test('validates dotted-quad IPv4 addresses', () {
      expect(isValidIpv4('192.168.1.1'), isTrue);
      expect(isValidIpv4('0.0.0.0'), isTrue);
      expect(isValidIpv4('255.255.255.255'), isTrue);

      expect(isValidIpv4('256.0.0.1'), isFalse);
      expect(isValidIpv4('192.168.1'), isFalse);
      expect(isValidIpv4('192.168.1.1.5'), isFalse);
      expect(isValidIpv4('not-an-ip'), isFalse);
      expect(isValidIpv4(''), isFalse);
    });

    test('converts IPv4 to int and sorts numerically (.2 before .10)', () {
      final ips = [
        '192.168.1.100',
        '192.168.1.2',
        '192.168.1.10',
        '192.168.1.1',
      ]..sort(RackEngine.compareIpv4);

      expect(ips, [
        '192.168.1.1',
        '192.168.1.2',
        '192.168.1.10',
        '192.168.1.100',
      ]);
      expect(ipv4ToInt('192.168.1.2')! < ipv4ToInt('192.168.1.10')!, isTrue);
      expect(ipv4ToInt('bad'), isNull);
    });

    test('checks CIDR membership accurately', () {
      expect(isIpInCidr('192.168.1.1', '192.168.1.0/24'), isTrue);
      expect(isIpInCidr('192.168.1.254', '192.168.1.0/24'), isTrue);
      expect(isIpInCidr('192.168.2.1', '192.168.1.0/24'), isFalse);
      expect(isIpInCidr('10.0.10.42', '10.0.10.0/24'), isTrue);
      expect(isIpInCidr('10.0.10.42', 'invalid'), isFalse);
    });

    test(
      'suggestNextAvailableIp skips gateway, used IPs, and returns null when full',
      () {
        expect(
          suggestNextAvailableIp('192.168.1.0/24', {
            '192.168.1.1', // gateway
            '192.168.1.2',
            '192.168.1.3',
            '192.168.1.10',
          }),
          '192.168.1.4',
        );

        // /30 has 2 usable hosts: .1 and .2 (.0 network, .3 broadcast)
        expect(
          suggestNextAvailableIp('10.10.0.0/30', {'10.10.0.1'}),
          '10.10.0.2',
        );
        expect(
          suggestNextAvailableIp('10.10.0.0/30', {'10.10.0.1', '10.10.0.2'}),
          isNull,
        );
      },
    );
  });

  group('Docker Port Collision Detection', () {
    final now = DateTime(2026, 12, 20);

    test(
      'flags same node + hostPort + protocol and allows different node or protocol',
      () {
        final services = [
          DockerService(
            id: 'svc-1',
            nodeId: 'node-a',
            serviceName: 'traefik',
            containerImage: 'traefik:v3',
            hostPort: 8080,
            containerPort: 80,
            protocol: PortProtocol.tcp,
            status: ServiceStatus.running,
            updatedAt: now,
          ),
          DockerService(
            id: 'svc-2',
            nodeId: 'node-a',
            serviceName: 'portainer',
            containerImage: 'portainer/portainer-ce',
            hostPort: 8080,
            containerPort: 9000,
            protocol: PortProtocol.tcp,
            status: ServiceStatus.degraded,
            updatedAt: now,
          ),
          // Same node & port, different protocol (UDP) -> allowed!
          DockerService(
            id: 'svc-3',
            nodeId: 'node-a',
            serviceName: 'dns-alt',
            containerImage: 'coredns/coredns',
            hostPort: 8080,
            containerPort: 53,
            protocol: PortProtocol.udp,
            status: ServiceStatus.running,
            updatedAt: now,
          ),
          // Different node, same port & protocol -> allowed!
          DockerService(
            id: 'svc-4',
            nodeId: 'node-b',
            serviceName: 'grafana',
            containerImage: 'grafana/grafana',
            hostPort: 8080,
            containerPort: 3000,
            protocol: PortProtocol.tcp,
            status: ServiceStatus.running,
            updatedAt: now,
          ),
        ];

        final conflicts = findPortConflicts(services);
        expect(conflicts, {'svc-1', 'svc-2'});
        expect(conflicts.contains('svc-3'), isFalse);
        expect(conflicts.contains('svc-4'), isFalse);
      },
    );
  });

  group('Cluster Capacity & Power Aggregator', () {
    final now = DateTime(2026, 12, 20);

    test('calculates counts, RAM, storage, active watts, and monthly kWh', () {
      final stats = computeClusterStats([
        LabNode(
          id: 'n1',
          assetCode: 'NODE-01',
          hostname: 'pve-host-01',
          nodeType: NodeType.bareMetal,
          ipAddress: '192.168.1.10',
          osName: 'Proxmox VE 8.3',
          cpuSpecs: 'EPYC',
          ramGb: 128,
          storageGb: 4000,
          powerWatts: 120,
          status: NodeStatus.online,
          updatedAt: now,
        ),
        LabNode(
          id: 'n2',
          assetCode: 'NODE-02',
          hostname: 'rpi5-edge-01',
          nodeType: NodeType.sbc,
          ipAddress: '192.168.1.30',
          osName: 'Raspberry Pi OS',
          cpuSpecs: 'ARM',
          ramGb: 8,
          storageGb: 128,
          powerWatts: 10,
          status: NodeStatus.maintenance,
          updatedAt: now,
        ),
        LabNode(
          id: 'n3',
          assetCode: 'NODE-03',
          hostname: 'gpu-box',
          nodeType: NodeType.bareMetal,
          ipAddress: '192.168.1.50',
          osName: 'Ubuntu',
          cpuSpecs: 'Ryzen',
          ramGb: 64,
          storageGb: 2000,
          powerWatts: 300,
          status: NodeStatus.offline,
          updatedAt: now,
        ),
        LabNode(
          id: 'n4',
          assetCode: 'NODE-04',
          hostname: 'retired-nas',
          nodeType: NodeType.nas,
          ipAddress: '192.168.1.99',
          osName: 'TrueNAS',
          cpuSpecs: 'Atom',
          ramGb: 16,
          storageGb: 8000,
          powerWatts: 60,
          status: NodeStatus.decommissioned,
          updatedAt: now,
        ),
      ]);

      expect(stats.onlineCount, 1);
      expect(stats.maintenanceCount, 1);
      expect(stats.offlineCount, 1);
      expect(stats.totalNodes, 3);
      expect(stats.totalRamGb, 200);
      expect(stats.totalStorageGb, 6128);
      expect(stats.totalStorageTb, closeTo(6.128, 0.001));
      // Offline & decommissioned nodes do not draw active watts: 120 + 10 = 130W
      expect(stats.totalWatts, 130);
      // 130 * 24 * 30 / 1000 = 93.6 kWh/mo
      expect(stats.estimatedMonthlyKwh, closeTo(93.6, 0.01));
    });

    test('handles empty node list with zero division-by-zero', () {
      final stats = computeClusterStats(const []);
      expect(stats.onlineCount, 0);
      expect(stats.totalNodes, 0);
      expect(stats.totalRamGb, 0);
      expect(stats.totalStorageTb, 0.0);
      expect(stats.totalWatts, 0);
      expect(stats.estimatedMonthlyKwh, 0.0);
    });
  });
}
