// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:nav_shield/src/controllers/nav_shield_controller.dart';
import 'package:nav_shield/src/screens/dashboard_screen.dart';
import 'package:nav_shield_client/nav_shield_client.dart';

class _FakeTelemetryEndpoint extends EndpointTelemetry {
  _FakeTelemetryEndpoint() : super(Client('http://localhost:8080/'));

  final List<TelemetryPoint> storedPoints = [];
  final List<SpoofingAlert> storedAlerts = [];
  int simulateCallCount = 0;
  int clearTrackCallCount = 0;
  int ingestCallCount = 0;
  int syncBalticCallCount = 0;

  @override
  Future<List<TelemetryPoint>> syncLiveBalticShips({int limit = 5}) async {
    syncBalticCallCount++;
    final now = DateTime.utc(2026, 12, 12, 16, 10, 0);
    final balticShips = [
      TelemetryPoint(
        id: storedPoints.length + 1,
        vesselId: 'MMSI-230985490',
        timestamp: now,
        latitude: 60.1699,
        longitude: 24.9384,
        reportedSpeedKnots: 14.2,
        headingDegrees: 125.0,
        isSpoofed: false,
        driftMeters: 2.8,
      ),
      TelemetryPoint(
        id: storedPoints.length + 2,
        vesselId: 'MMSI-230999888',
        timestamp: now.subtract(const Duration(seconds: 5)),
        latitude: 61.1277,
        longitude: 21.6512,
        reportedSpeedKnots: 11.7,
        headingDegrees: 210.5,
        isSpoofed: false,
        driftMeters: 1.9,
      ),
    ];
    for (final s in balticShips.reversed) {
      if (!storedPoints.any(
        (p) => p.vesselId == s.vesselId && p.timestamp == s.timestamp,
      )) {
        storedPoints.insert(0, s);
      }
    }
    return balticShips.take(limit).toList();
  }

  @override
  Future<List<TelemetryPoint>> getRecentTelemetry(
    String vesselId, {
    required int limit,
  }) async {
    return storedPoints
        .where((p) => p.vesselId == vesselId)
        .take(limit)
        .toList();
  }

  @override
  Future<List<SpoofingAlert>> getActiveAlerts({required int limit}) async {
    return storedAlerts.take(limit).toList();
  }

  @override
  Future<TelemetryPoint> ingestTelemetry(TelemetryPoint point) async {
    ingestCallCount++;
    final isJump =
        point.reportedSpeedKnots > 60 ||
        (storedPoints.isNotEmpty &&
            (point.latitude - storedPoints.first.latitude).abs() > 0.05);
    final drift = isJump ? 14800.0 : 4.2;
    final inserted = point.copyWith(
      id: storedPoints.length + 1,
      isSpoofed: isJump,
      driftMeters: drift,
    );
    storedPoints.insert(0, inserted);
    if (isJump) {
      storedAlerts.insert(
        0,
        SpoofingAlert(
          id: storedAlerts.length + 1,
          vesselId: point.vesselId,
          detectedAt: point.timestamp,
          severity: 'CRITICAL',
          reason: 'Kinematic threshold exceeded.',
          calculatedSpeedKnots: 1450.0,
          driftMeters: drift,
          latitude: point.latitude,
          longitude: point.longitude,
        ),
      );
    }
    return inserted;
  }

  @override
  Future<int> clearTrack(String vesselId) async {
    clearTrackCallCount++;
    final pCount = storedPoints.where((p) => p.vesselId == vesselId).length;
    final aCount = storedAlerts.where((a) => a.vesselId == vesselId).length;
    storedPoints.removeWhere((p) => p.vesselId == vesselId);
    storedAlerts.removeWhere((a) => a.vesselId == vesselId);
    return pCount + aCount;
  }

  @override
  Future<List<TelemetryPoint>> simulateSpoofAttack(String vesselId) async {
    simulateCallCount++;
    final baseTime = DateTime.utc(2026, 12, 12, 15, 0, 0);
    final points = <TelemetryPoint>[
      for (var i = 0; i < 5; i++)
        TelemetryPoint(
          id: i + 1,
          vesselId: vesselId,
          timestamp: baseTime.add(Duration(seconds: i * 10)),
          latitude: 11.4000 + i * 0.001,
          longitude: 92.7000 + i * 0.001,
          reportedSpeedKnots: 18.6,
          headingDegrees: 135.0,
          isSpoofed: false,
          driftMeters: 3.5,
        ),
      TelemetryPoint(
        id: 6,
        vesselId: vesselId,
        timestamp: baseTime.add(const Duration(seconds: 50)),
        latitude: 11.5000,
        longitude: 92.8100,
        reportedSpeedKnots: 18.6,
        headingDegrees: 135.0,
        isSpoofed: true,
        driftMeters: 12450.0,
      ),
      TelemetryPoint(
        id: 7,
        vesselId: vesselId,
        timestamp: baseTime.add(const Duration(seconds: 60)),
        latitude: 11.3500,
        longitude: 92.9500,
        reportedSpeedKnots: 18.6,
        headingDegrees: 135.0,
        isSpoofed: true,
        driftMeters: 21800.0,
      ),
    ];

    storedPoints
      ..clear()
      ..addAll(points.reversed);

    storedAlerts
      ..clear()
      ..addAll([
        SpoofingAlert(
          id: 2,
          vesselId: vesselId,
          detectedAt: baseTime.add(const Duration(seconds: 60)),
          severity: 'CRITICAL',
          reason: 'Dead-reckoning drift 21800.0 m exceeds 500 m threshold.',
          calculatedSpeedKnots: 2100.0,
          driftMeters: 21800.0,
          latitude: 11.3500,
          longitude: 92.9500,
        ),
        SpoofingAlert(
          id: 1,
          vesselId: vesselId,
          detectedAt: baseTime.add(const Duration(seconds: 50)),
          severity: 'CRITICAL',
          reason: 'Dead-reckoning drift 12450.0 m exceeds 500 m threshold.',
          calculatedSpeedKnots: 1940.0,
          driftMeters: 12450.0,
          latitude: 11.5000,
          longitude: 92.8100,
        ),
      ]);

    return points;
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestApp(NavShieldController controller) {
    return MaterialApp(
      theme: ThemeData.dark(useMaterial3: true),
      home: DashboardScreen(controller: controller),
    );
  }

  testWidgets(
    'shows empty state, simulates spoof attack, and resets nominal track',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeEndpoint = _FakeTelemetryEndpoint();
      final controller = NavShieldController(
        telemetryEndpoint: fakeEndpoint,
        pollInterval: const Duration(hours: 1),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(buildTestApp(controller));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        find.text('No telemetry points for MV-HORIZON-01 yet'),
        findsOneWidget,
      );

      await tester.tap(find.text('Simulate Spoof Attack').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(fakeEndpoint.simulateCallCount, equals(1));
      expect(controller.activeAttackMode, equals(AttackMode.teleportJump));
      expect(controller.isSpoofedActive, isTrue);
      expect(controller.currentDriftMeters, greaterThan(14000.0));
      expect(find.text('SPOOF DETECTED'), findsOneWidget);
      expect(find.text('Reset Nominal Track'), findsOneWidget);

      // Subsequent 2s live tick remains spoofed until Reset Nominal Track.
      await controller.performLiveTick();
      await tester.pump();
      expect(controller.isSpoofedActive, isTrue);
      expect(controller.currentDriftMeters, greaterThan(500.0));

      await tester.tap(find.text('Reset Nominal Track'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(fakeEndpoint.clearTrackCallCount, equals(1));
      expect(fakeEndpoint.ingestCallCount, equals(2));
      expect(controller.activeAttackMode, equals(AttackMode.nominal));
      expect(controller.isSpoofedActive, isFalse);
      expect(find.text('GPS LOCKED'), findsOneWidget);
    },
  );

  testWidgets(
    'live tick uploads TelemetryPoint and all 5 navigation tabs work',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      String? copiedClipboardText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (methodCall) async {
          if (methodCall.method == 'Clipboard.setData') {
            final args = methodCall.arguments as Map<dynamic, dynamic>;
            copiedClipboardText = args['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      final fakeEndpoint = _FakeTelemetryEndpoint();
      await fakeEndpoint.simulateSpoofAttack('MV-HORIZON-01');
      fakeEndpoint.simulateCallCount = 0;

      final controller = NavShieldController(
        telemetryEndpoint: fakeEndpoint,
        pollInterval: const Duration(hours: 1),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(buildTestApp(controller));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Interactive satellite tile selection in GNSS matrix.
      await tester.tap(find.text('G04'));
      await tester.pump();
      expect(find.textContaining('GPS G04'), findsOneWidget);

      // Export Report clipboard copy.
      await tester.tap(find.text('Export Report'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(copiedClipboardText, contains('"vesselId": "MV-HORIZON-01"'));

      // Tab 1: Live Radar.
      await tester.tap(find.text('Live Radar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Radar Vector Strip'), findsOneWidget);
      expect(find.text('21,800.0 m'), findsOneWidget);

      // Tab 2: Alerts + Inspection modal.
      await tester.tap(find.text('Alerts'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Active Spoofing Alert Log'), findsOneWidget);

      await tester.tap(find.text('MV-HORIZON-01').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('Kinematic Spoof Breakdown'), findsOneWidget);
      await tester.tap(find.text('Close Inspector'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Tab 3: Simulator + Manual DB injector + One-click attack.
      await tester.tap(find.text('Simulator'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Interactive Attack Control Deck'), findsOneWidget);

      await tester.tap(find.text('Send to Database'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(fakeEndpoint.ingestCallCount, equals(1));

      await tester.tap(find.text('Gradual Drift'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(controller.attackMode, equals(AttackMode.gradualDrift));
      expect(fakeEndpoint.ingestCallCount, equals(2));

      // Tab 4: Settings + Reset Database Telemetry.
      await tester.tap(find.text('Settings'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('NavShield Detection & Telemetry Settings'),
        findsOneWidget,
      );

      await tester.tap(find.text('Reset Database Telemetry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(fakeEndpoint.clearTrackCallCount, equals(1));
    },
  );

  testWidgets('renders compact responsive layout at 800x600 without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakeEndpoint = _FakeTelemetryEndpoint();
    final controller = NavShieldController(
      telemetryEndpoint: fakeEndpoint,
      pollInterval: const Duration(hours: 1),
    );
    addTearDown(controller.dispose);

    await tester.pumpWidget(buildTestApp(controller));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('NavShield'), findsOneWidget);
    expect(find.text('GNSS & Sensor Integrity'), findsOneWidget);
  });

  testWidgets(
    'Filter Corridors and Signal Analytics modals work with live data',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeEndpoint = _FakeTelemetryEndpoint();
      await fakeEndpoint.simulateSpoofAttack('MV-HORIZON-01');
      fakeEndpoint.simulateCallCount = 0;

      final controller = NavShieldController(
        telemetryEndpoint: fakeEndpoint,
        pollInterval: const Duration(hours: 1),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(buildTestApp(controller));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Open Filter Corridors sheet.
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Filter Corridors & Telemetry'), findsOneWidget);
      await tester.tap(find.text('Spoofed Only'));
      await tester.pump();
      await tester.tap(find.text('Apply Filters'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(controller.hasActiveFilters, isTrue);
      expect(
        controller.statusFilter,
        equals(TelemetryStatusFilter.spoofedOnly),
      );
      // Nominal rows filtered out from Telemetry & Alert Feed.
      expect(find.text('NOMINAL'), findsNothing);
      expect(find.text('CRITICAL'), findsWidgets);

      // Switch corridor to BOM -> DXB.
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('BOM → DXB (Arabian Sea)'));
      await tester.pump();
      await tester.tap(find.text('Apply Filters'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(controller.selectedVesselId, equals('MV-ARABIAN-04'));
      expect(find.text('BOM'), findsWidgets);
      expect(find.text('DXB'), findsWidgets);

      // Reset filters back to All Corridors / MV-HORIZON-01.
      await tester.tap(find.byIcon(Icons.tune_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Reset'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(controller.hasActiveFilters, isFalse);
      expect(controller.selectedVesselId, equals('MV-HORIZON-01'));

      // Open Signal Analytics modal and verify live DB metrics + live update.
      await tester.tap(find.byIcon(Icons.analytics_outlined));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Signal & Corridor Analytics'), findsOneWidget);
      expect(find.text('TOTAL POINTS INGESTED'), findsOneWidget);
      expect(find.text('7'), findsWidgets);
      expect(find.text('Live Drift Trend (Last 7 Points)'), findsOneWidget);
      expect(find.text('Corridor Breakdown'), findsOneWidget);
      expect(find.text('GNSS Constellation Health'), findsOneWidget);

      // Live tick updates analytics modal in real time while open.
      await controller.performLiveTick();
      await tester.pump();
      expect(find.text('Live Drift Trend (Last 8 Points)'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
    },
  );

  testWidgets(
    'switches to Live Ships (Baltic) AIS mode and supports spoof simulation',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final fakeEndpoint = _FakeTelemetryEndpoint();
      final controller = NavShieldController(
        telemetryEndpoint: fakeEndpoint,
        pollInterval: const Duration(hours: 1),
        balticPollInterval: const Duration(hours: 1),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(buildTestApp(controller));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('Live Ships (Baltic)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(fakeEndpoint.syncBalticCallCount, equals(1));
      expect(controller.isLiveBalticMode, isTrue);
      expect(controller.selectedVesselId, equals('MMSI-230985490'));
      expect(find.text('BALTIC SEA • LIVE AIS'), findsWidgets);
      expect(find.text('60.1699°'), findsOneWidget);
      expect(find.text('24.9384°'), findsOneWidget);
      expect(
        find.text('AIS Data: Fintraffic / digitraffic.fi (CC 4.0 BY)'),
        findsOneWidget,
      );

      // Simulate Spoof Attack on top of the real Baltic MMSI.
      await tester.tap(find.text('Simulate Spoof Attack').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(controller.selectedVesselId, equals('MMSI-230985490'));
      expect(controller.isSpoofedActive, isTrue);
      expect(find.text('SPOOF DETECTED'), findsOneWidget);
    },
  );
}
