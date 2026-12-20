import 'package:nav_shield_server/src/generated/protocol.dart';
import 'package:nav_shield_server/src/services/spoofing_detector.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Given Telemetry endpoint', (sessionBuilder, endpoints) {
    test(
      'ingestTelemetry persists normal points and raises SpoofingAlert on GPS jump',
      () async {
        const vesselId = 'VESSEL-HORMUZ-1';
        final t0 = DateTime.utc(2026, 12, 12, 12, 0, 0);

        final first = await endpoints.telemetry.ingestTelemetry(
          sessionBuilder,
          TelemetryPoint(
            vesselId: vesselId,
            timestamp: t0,
            latitude: 26.5667,
            longitude: 56.2500,
            reportedSpeedKnots: 18.0,
            headingDegrees: 90.0,
            isSpoofed: false,
            driftMeters: 0.0,
          ),
        );
        expect(first.id, isNotNull);
        expect(first.isSpoofed, isFalse);

        final nextPos = SpoofingDetector.predictDeadReckoning(
          first.latitude,
          first.longitude,
          18.0,
          90.0,
          10.0,
        );
        final second = await endpoints.telemetry.ingestTelemetry(
          sessionBuilder,
          TelemetryPoint(
            vesselId: vesselId,
            timestamp: t0.add(const Duration(seconds: 10)),
            latitude: nextPos.latitude,
            longitude: nextPos.longitude,
            reportedSpeedKnots: 18.0,
            headingDegrees: 90.0,
            isSpoofed: false,
            driftMeters: 0.0,
          ),
        );
        expect(second.isSpoofed, isFalse);
        expect(second.driftMeters, lessThan(1.0));

        // Inject a 0.1 degree jump (~11 km in 10s).
        final spoofed = await endpoints.telemetry.ingestTelemetry(
          sessionBuilder,
          TelemetryPoint(
            vesselId: vesselId,
            timestamp: t0.add(const Duration(seconds: 20)),
            latitude: nextPos.latitude + 0.1,
            longitude: nextPos.longitude,
            reportedSpeedKnots: 18.0,
            headingDegrees: 90.0,
            isSpoofed: false,
            driftMeters: 0.0,
          ),
        );
        expect(spoofed.isSpoofed, isTrue);
        expect(spoofed.driftMeters, greaterThan(500.0));

        final recent = await endpoints.telemetry.getRecentTelemetry(
          sessionBuilder,
          vesselId,
          limit: 10,
        );
        expect(recent, hasLength(3));
        expect(recent.first.id, equals(spoofed.id));

        final alerts = await endpoints.telemetry.getActiveAlerts(
          sessionBuilder,
          limit: 10,
        );
        expect(alerts, hasLength(1));
        expect(alerts.first.vesselId, equals(vesselId));
        expect(alerts.first.severity, equals('CRITICAL'));
      },
    );

    test(
      'simulateSpoofAttack injects 5 normal points followed by 2 spoofed points',
      () async {
        const vesselId = 'MV-NAVSHIELD-SIM';

        final points = await endpoints.telemetry.simulateSpoofAttack(
          sessionBuilder,
          vesselId,
        );
        expect(points, hasLength(7));

        for (var i = 0; i < 5; i++) {
          expect(points[i].isSpoofed, isFalse);
        }
        expect(points[5].isSpoofed, isTrue);
        expect(points[5].driftMeters, greaterThan(14000.0));
        expect(points[6].isSpoofed, isTrue);
        expect(points[6].driftMeters, greaterThan(14000.0));

        final recent = await endpoints.telemetry.getRecentTelemetry(
          sessionBuilder,
          vesselId,
          limit: 50,
        );
        expect(recent, hasLength(7));

        final alerts = await endpoints.telemetry.getActiveAlerts(
          sessionBuilder,
          limit: 25,
        );
        expect(alerts.where((a) => a.vesselId == vesselId), hasLength(2));
      },
    );

    test(
      'simulateScenario TELEPORT_JUMP flags 15 km jump in 2 seconds as CRITICAL',
      () async {
        const vesselId = 'MV-TELEPORT-1';
        final points = await endpoints.telemetry.simulateScenario(
          sessionBuilder,
          vesselId,
          'TELEPORT_JUMP',
        );
        expect(points, hasLength(2));
        expect(points.first.isSpoofed, isFalse);
        expect(points.last.isSpoofed, isTrue);
        expect(points.last.driftMeters, greaterThan(14000.0));

        final alerts = await endpoints.telemetry.getActiveAlerts(
          sessionBuilder,
          limit: 10,
        );
        final alert = alerts.firstWhere((a) => a.vesselId == vesselId);
        expect(alert.severity, equals('CRITICAL'));
      },
    );

    test(
      'simulateScenario GRADUAL_DRIFT crosses 500 m threshold on step 5',
      () async {
        const vesselId = 'MV-DRIFT-1';
        final points = await endpoints.telemetry.simulateScenario(
          sessionBuilder,
          vesselId,
          'GRADUAL_DRIFT',
        );
        // Baseline + 5 gradual drift steps = 6 points.
        expect(points, hasLength(6));
        for (var i = 0; i < 5; i++) {
          expect(points[i].isSpoofed, isFalse);
        }
        expect(points[5].isSpoofed, isTrue);
        expect(points[5].driftMeters, greaterThan(500.0));
      },
    );

    test(
      'simulateScenario SPEED_ANOMALY flags 140 kt cargo vessel velocity spike',
      () async {
        const vesselId = 'MV-CARGO-140';
        final points = await endpoints.telemetry.simulateScenario(
          sessionBuilder,
          vesselId,
          'SPEED_ANOMALY',
        );
        expect(points, hasLength(2));
        expect(points.first.isSpoofed, isFalse);
        expect(points.last.isSpoofed, isTrue);

        final alerts = await endpoints.telemetry.getActiveAlerts(
          sessionBuilder,
          limit: 10,
        );
        final alert = alerts.firstWhere((a) => a.vesselId == vesselId);
        expect(alert.calculatedSpeedKnots, closeTo(140.0, 2.0));
      },
    );

    test(
      'clearTrack deletes telemetry points and spoofing alerts for vesselId',
      () async {
        const vesselId = 'MV-CLEAR-TRACK';
        await endpoints.telemetry.simulateSpoofAttack(sessionBuilder, vesselId);

        final deletedCount = await endpoints.telemetry.clearTrack(
          sessionBuilder,
          vesselId,
        );
        expect(deletedCount, equals(9)); // 7 telemetry points + 2 alerts

        final remainingTelemetry = await endpoints.telemetry.getRecentTelemetry(
          sessionBuilder,
          vesselId,
          limit: 50,
        );
        expect(remainingTelemetry, isEmpty);

        final remainingAlerts = await endpoints.telemetry.getActiveAlerts(
          sessionBuilder,
          limit: 25,
        );
        expect(remainingAlerts.where((a) => a.vesselId == vesselId), isEmpty);
      },
    );
  });
}
