// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rack_pod/controllers/rack_controller.dart';
import 'package:rack_pod/main.dart';
import 'package:rack_pod/models/rack_models.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('InMemoryRackController', () {
    test('detects port collisions and suggests next free IP', () {
      final controller = InMemoryRackController();

      expect(controller.portCollisions, hasLength(1));
      expect(controller.portCollisions.first.hostPort, 8080);
      expect(controller.portCollisions.first.protocol, PortProtocol.tcp);

      // .1 and .2 are allocated in 192.168.1.0/24; .3 should be suggested next.
      expect(controller.suggestNextFreeIp('192.168.1.0/24'), '192.168.1.3');
      // 10.0.10.1 is gateway, so .2 is free.
      expect(controller.suggestNextFreeIp('10.0.10.0/24'), '10.0.10.2');

      controller.dispose();
    });

    test('exports UTF-8 BOM CSV with full Home-Lab inventory columns', () {
      final controller = InMemoryRackController();
      final csv = controller.exportCsv();

      expect(csv.startsWith('\uFEFF'), isTrue);
      expect(
        csv,
        contains(
          'assetCode,hostname,nodeType,ipAddress,macAddress,subnetCidr,'
          'osName,cpuSpecs,ramGb,storageGb,powerWatts,status,'
          'activeServicesCount,updatedAt',
        ),
      );
      expect(csv, contains('pve-core-01'));
      expect(csv, contains('192.168.1.10'));

      controller.dispose();
    });
  });

  group('RackPod Workspace UI', () {
    Future<void> pumpApp(
      WidgetTester tester, {
      Size size = const Size(1440, 900),
      InMemoryRackController? controller,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final ctrl = controller ?? InMemoryRackController();
      if (controller == null) {
        addTearDown(ctrl.dispose);
      }

      await tester.pumpWidget(RackPodApp(controller: ctrl));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'renders desktop workspace, telemetry, and all 4 tabs cleanly',
      (tester) async {
        await pumpApp(tester);

        expect(find.text('RackPod'), findsOneWidget);
        expect(find.text('CLUSTER TELEMETRY'), findsOneWidget);
        expect(find.text('pve-core-01'), findsOneWidget);

        // Switch to Table mode in Rack Overview
        await tester.tap(find.text('Table'));
        await tester.pumpAndSettle();
        expect(find.text('HARDWARE SPECS'), findsOneWidget);

        // Navigate to Docker Port Matrix and verify collision banner
        await tester.tap(find.text('Docker Port Matrix'));
        await tester.pumpAndSettle();
        expect(find.textContaining('PORT COLLISION DETECTED'), findsOneWidget);
        expect(find.text('COLLISION'), findsNWidgets(2));

        // Navigate to IPAM Subnet Map and trigger Suggest Next Free IP
        await tester.tap(find.text('IPAM Subnet Map'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Suggest Next Free IP'));
        await tester.pumpAndSettle();
        expect(
          find.text('Next available IP in 192.168.1.0/24: 192.168.1.3'),
          findsOneWidget,
        );

        // Navigate to Maintenance Ledger
        await tester.tap(find.text('Maintenance Ledger'));
        await tester.pumpAndSettle();
        expect(find.text('OS Upgrade'), findsWidgets);
      },
    );

    testWidgets('renders empty-lab states cleanly across all views', (
      tester,
    ) async {
      final ctrl = InMemoryRackController(seedDemoData: false);
      addTearDown(ctrl.dispose);
      await pumpApp(tester, controller: ctrl);

      expect(find.text('No matching nodes'), findsOneWidget);
      expect(find.text('0 / 0'), findsOneWidget);

      await tester.tap(find.text('Docker Port Matrix'));
      await tester.pumpAndSettle();
      expect(find.text('No Docker port bindings match'), findsOneWidget);
      expect(find.textContaining('PORT COLLISION DETECTED'), findsNothing);

      await tester.tap(find.text('IPAM Subnet Map'));
      await tester.pumpAndSettle();
      expect(find.text('No IP allocations in 192.168.1.0/24'), findsOneWidget);
      expect(find.text('0.0%'), findsOneWidget);

      await tester.tap(find.text('Maintenance Ledger'));
      await tester.pumpAndSettle();
      expect(find.text('No maintenance entries match'), findsOneWidget);

      // Add a bare node with 0 services & 0 maintenance logs and inspect it
      await ctrl.addNode(
        assetCode: 'NODE-01',
        hostname: 'clean-node',
        nodeType: NodeType.sbc,
        ipAddress: '192.168.1.10',
        subnetCidr: '192.168.1.0/24',
        osName: 'Debian 12',
        cpuSpecs: 'ARM',
        ramGb: 8,
        storageGb: 64,
        powerWatts: 5,
        status: NodeStatus.online,
      );
      await tester.tap(find.text('Rack Overview'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('clean-node'));
      await tester.pumpAndSettle();

      expect(
        find.text('No Docker port bindings on this host.'),
        findsOneWidget,
      );
      expect(
        find.text('No maintenance events recorded for this node.'),
        findsOneWidget,
      );
    });

    testWidgets('renders narrow viewport without layout overflow', (
      tester,
    ) async {
      await pumpApp(tester, size: const Size(780, 640));

      expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
      expect(find.text('pve-core-01'), findsOneWidget);

      // Open mobile drawer
      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      expect(find.text('RackPod'), findsOneWidget);
    });

    testWidgets('opens and closes Node Inspector Drawer with Esc', (
      tester,
    ) async {
      final ctrl = InMemoryRackController();
      addTearDown(ctrl.dispose);
      await pumpApp(tester, controller: ctrl);

      await tester.tap(find.text('pve-core-01'));
      await tester.pumpAndSettle();

      expect(find.text('OPERATIONAL STATE'), findsOneWidget);
      expect(find.text('+ Add Port Mapping'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(ctrl.selectedNodeId, isNull);
      expect(find.text('OPERATIONAL STATE'), findsNothing);
    });

    testWidgets(
      'supports N to open Add Node modal and Ctrl+K to focus search',
      (tester) async {
        final ctrl = InMemoryRackController();
        addTearDown(ctrl.dispose);
        await pumpApp(tester, controller: ctrl);

        // Press N when not typing in a text field -> Add Node modal
        await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
        await tester.pumpAndSettle();
        expect(find.text('Add Lab Node'), findsOneWidget);

        // Press Esc -> closes modal
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Add Lab Node'), findsNothing);

        // Ctrl+K focuses search bar and filters results
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).first, 'truenas');
        await tester.pumpAndSettle();
        expect(ctrl.filteredNodes, hasLength(1));
        expect(ctrl.filteredNodes.first.hostname, 'truenas-vault');
      },
    );

    testWidgets('status filter chips and sync pill work', (tester) async {
      final ctrl = InMemoryRackController();
      addTearDown(ctrl.dispose);
      await pumpApp(tester, controller: ctrl);

      await tester.tap(find.text('Offline').first);
      await tester.pumpAndSettle();
      expect(ctrl.filteredNodes, hasLength(1));
      expect(ctrl.filteredNodes.first.hostname, 'gpu-runner-01');

      await tester.tap(find.text('All').first);
      await tester.pumpAndSettle();
      expect(ctrl.filteredNodes, hasLength(6));

      // Trigger sync via pill
      await tester.tap(find.text('Synced'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(ctrl.syncStatus, SyncStatus.syncing);
      await tester.pumpAndSettle();
      expect(ctrl.syncStatus, SyncStatus.synced);
    });
  });
}
