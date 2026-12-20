import 'package:rack_pod_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  group('CRDT Protocol Serialization', () {
    test(
      'round-trips LabNode, DockerService, IpAllocation, and MaintenanceLog',
      () {
        const uuid = Uuid();
        final nodeId = uuid.v7obj();
        final now = DateTime.utc(2026, 12, 20, 10, 0);

        final node = LabNode(
          id: nodeId,
          assetCode: 'NODE-01',
          hostname: 'pve-host-01',
          nodeType: 'bare_metal',
          ipAddress: '192.168.1.10',
          macAddress: 'A8:A1:59:24:11:02',
          osName: 'Proxmox VE 8.3',
          cpuSpecs: 'EPYC 7313P',
          ramGb: 128,
          storageGb: 4000,
          powerWatts: 135,
          status: 'online',
          updatedAt: now,
        );
        final decodedNode = LabNode.fromJson(node.toJson());
        expect(decodedNode.id, nodeId);
        expect(decodedNode.assetCode, 'NODE-01');
        expect(decodedNode.subnetCidr, '192.168.1.0/24');

        final svc = DockerService(
          id: uuid.v7obj(),
          nodeId: nodeId,
          serviceName: 'postgres-meta',
          containerImage: 'postgres:16-alpine',
          hostPort: 8090,
          containerPort: 5432,
          status: 'running',
          updatedAt: now,
        );
        final decodedSvc = DockerService.fromJson(svc.toJson());
        expect(decodedSvc.nodeId, nodeId);
        expect(decodedSvc.protocol, 'tcp');

        final alloc = IpAllocation(
          id: uuid.v7obj(),
          subnetCidr: '192.168.1.0/24',
          ipAddress: '192.168.1.10',
          nodeId: nodeId,
          allocationType: 'static',
          label: 'pve-host-01',
          updatedAt: now,
        );
        final decodedAlloc = IpAllocation.fromJson(alloc.toJson());
        expect(decodedAlloc.ipAddress, '192.168.1.10');

        final log = MaintenanceLog(
          id: uuid.v7obj(),
          nodeId: nodeId,
          logType: 'os_upgrade',
          timestamp: now,
          actor: 'somnath',
          details: 'Kernel patched',
        );
        final decodedLog = MaintenanceLog.fromJson(log.toJson());
        expect(decodedLog.downtimeMinutes, 0);
        expect(decodedLog.actor, 'somnath');
      },
    );
  });

  withServerpod(
    'Given synced CRDT models and migrations',
    (sessionBuilder, endpoints) {
      test(
        'persists synced rows per space, enforces spaceId uniqueness, and cascades deletes',
        () async {
          final initSession = sessionBuilder.build();
          initSession.server.serverpod.initializeOfflineSync(
            syncTables: syncTables,
          );
          await initSession.close();

          final session = sessionBuilder.build();
          try {
            const uuid = Uuid();
            final userA = uuid.v4obj();
            final userB = uuid.v4obj();
            final now = DateTime.now().toUtc();

            final nodeA = await session.db.transactionForUser(userA, (
              tx,
            ) async {
              final inserted = await LabNode.db.insertRow(
                session,
                LabNode(
                  assetCode: 'NODE-01',
                  hostname: 'pve-host-01',
                  nodeType: 'bare_metal',
                  ipAddress: '192.168.1.10',
                  osName: 'Proxmox VE 8.3',
                  cpuSpecs: 'EPYC',
                  ramGb: 128,
                  storageGb: 4000,
                  powerWatts: 135,
                  status: 'online',
                  updatedAt: now,
                ),
                transaction: tx,
              );

              await DockerService.db.insertRow(
                session,
                DockerService(
                  nodeId: inserted.id!,
                  serviceName: 'portainer',
                  containerImage: 'portainer/portainer-ce:2.21.4',
                  hostPort: 9443,
                  containerPort: 9443,
                  status: 'running',
                  updatedAt: now,
                ),
                transaction: tx,
              );

              await IpAllocation.db.insertRow(
                session,
                IpAllocation(
                  subnetCidr: '192.168.1.0/24',
                  ipAddress: '192.168.1.10',
                  nodeId: inserted.id!,
                  allocationType: 'static',
                  label: 'pve-host-01',
                  updatedAt: now,
                ),
                transaction: tx,
              );

              await MaintenanceLog.db.insertRow(
                session,
                MaintenanceLog(
                  nodeId: inserted.id!,
                  logType: 'backup',
                  timestamp: now,
                  downtimeMinutes: 0,
                  actor: 'cron',
                  details: 'Initial snapshot verified.',
                ),
                transaction: tx,
              );

              return inserted;
            });

            // Another user's personal space can independently use NODE-01 & 192.168.1.10.
            final nodeB = await session.db.transactionForUser(userB, (
              tx,
            ) async {
              return LabNode.db.insertRow(
                session,
                LabNode(
                  assetCode: 'NODE-01',
                  hostname: 'other-lab-node',
                  nodeType: 'sbc',
                  ipAddress: '192.168.1.10',
                  osName: 'Debian 12',
                  cpuSpecs: 'ARM',
                  ramGb: 8,
                  storageGb: 64,
                  powerWatts: 6,
                  status: 'online',
                  updatedAt: now,
                ),
                transaction: tx,
              );
            });
            expect(nodeB.id, isNot(nodeA.id));

            // Deleting nodeA cascades to its DockerService, IpAllocation, and MaintenanceLog.
            await session.db.transactionForUser(userA, (tx) async {
              await LabNode.db.deleteRow(session, nodeA, transaction: tx);
              final remainingServices = await DockerService.db.find(
                session,
                where: (t) => t.nodeId.equals(nodeA.id!),
                transaction: tx,
              );
              final remainingAllocs = await IpAllocation.db.find(
                session,
                where: (t) => t.nodeId.equals(nodeA.id!),
                transaction: tx,
              );
              final remainingLogs = await MaintenanceLog.db.find(
                session,
                where: (t) => t.nodeId.equals(nodeA.id!),
                transaction: tx,
              );
              expect(remainingServices, isEmpty);
              expect(remainingAllocs, isEmpty);
              expect(remainingLogs, isEmpty);
            });
          } finally {
            await session.close();
          }
        },
      );
    },
    databaseInterceptor: offlineSyncDatabaseInterceptor,
    rollbackDatabase: RollbackDatabase.disabled,
  );
}
