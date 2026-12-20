import 'package:nav_shield_server/src/generated/protocol.dart';
import 'package:nav_shield_server/src/services/spoofing_detector.dart';
import 'package:test/test.dart';

void main() {
  group('SpoofingDetector', () {
    test('haversineDistanceMeters computes zero for identical points', () {
      final distance = SpoofingDetector.haversineDistanceMeters(
        26.5667,
        56.2500,
        26.5667,
        56.2500,
      );
      expect(distance, equals(0.0));
    });

    test('haversineDistanceMeters matches 1 degree latitude arc length', () {
      final distance = SpoofingDetector.haversineDistanceMeters(
        0.0,
        0.0,
        1.0,
        0.0,
      );
      // 1 deg on R = 6,371,000 m is ~111,194.93 m
      expect(distance, closeTo(111194.93, 1.0));
    });

    test('predictDeadReckoning moves accurately along heading', () {
      const startLat = 26.5667;
      const startLon = 56.2500;
      const speedKnots = 20.0;
      const headingDegrees = 90.0; // Due east
      const deltaSeconds = 60.0;

      final predicted = SpoofingDetector.predictDeadReckoning(
        startLat,
        startLon,
        speedKnots,
        headingDegrees,
        deltaSeconds,
      );

      final traveled = SpoofingDetector.haversineDistanceMeters(
        startLat,
        startLon,
        predicted.latitude,
        predicted.longitude,
      );
      final expectedMeters =
          speedKnots * SpoofingDetector.knotsToMetersPerSecond * deltaSeconds;
      expect(traveled, closeTo(expectedMeters, 0.5));
      expect(predicted.longitude, greaterThan(startLon));
    });

    test(
      'evaluateTelemetry establishes baseline when previousPoint is null',
      () {
        final point = TelemetryPoint(
          vesselId: 'VESSEL-1',
          timestamp: DateTime.utc(2026, 12, 12, 10, 0, 0),
          latitude: 26.5667,
          longitude: 56.2500,
          reportedSpeedKnots: 15.0,
          headingDegrees: 45.0,
          isSpoofed: false,
          driftMeters: 0.0,
        );

        final result = SpoofingDetector.evaluateTelemetry(null, point);
        expect(result.isSpoofed, isFalse);
        expect(result.severity, equals('LOW'));
        expect(result.driftMeters, equals(0.0));
        expect(result.calculatedSpeedKnots, equals(15.0));
      },
    );

    test('evaluateTelemetry accepts normal maritime movement', () {
      final prev = TelemetryPoint(
        vesselId: 'VESSEL-1',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 0),
        latitude: 26.5667,
        longitude: 56.2500,
        reportedSpeedKnots: 18.0,
        headingDegrees: 60.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );
      final nextPos = SpoofingDetector.predictDeadReckoning(
        prev.latitude,
        prev.longitude,
        prev.reportedSpeedKnots,
        prev.headingDegrees,
        10.0,
      );
      final incoming = TelemetryPoint(
        vesselId: 'VESSEL-1',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 10),
        latitude: nextPos.latitude,
        longitude: nextPos.longitude,
        reportedSpeedKnots: 18.0,
        headingDegrees: 60.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );

      final result = SpoofingDetector.evaluateTelemetry(prev, incoming);
      expect(result.isSpoofed, isFalse);
      expect(result.driftMeters, lessThan(1.0));
      expect(result.calculatedSpeedKnots, closeTo(18.0, 0.2));
    });

    test('evaluateTelemetry flags maritime speed over 60 knots', () {
      final prev = TelemetryPoint(
        vesselId: 'VESSEL-1',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 0),
        latitude: 26.5667,
        longitude: 56.2500,
        reportedSpeedKnots: 80.0,
        headingDegrees: 0.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );
      final nextPos = SpoofingDetector.predictDeadReckoning(
        prev.latitude,
        prev.longitude,
        80.0,
        0.0,
        60.0,
      );
      final incoming = TelemetryPoint(
        vesselId: 'VESSEL-1',
        timestamp: DateTime.utc(2026, 12, 12, 10, 1, 0),
        latitude: nextPos.latitude,
        longitude: nextPos.longitude,
        reportedSpeedKnots: 80.0,
        headingDegrees: 0.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );

      final result = SpoofingDetector.evaluateTelemetry(prev, incoming);
      expect(result.isSpoofed, isTrue);
      expect(result.calculatedSpeedKnots, greaterThan(60.0));
      expect(result.severity, equals('MEDIUM'));
    });

    test('evaluateTelemetry allows normal aviation speed under 650 knots', () {
      final prev = TelemetryPoint(
        vesselId: 'AIR-402',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 0),
        latitude: 26.5667,
        longitude: 56.2500,
        reportedSpeedKnots: 450.0,
        headingDegrees: 90.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );
      final nextPos = SpoofingDetector.predictDeadReckoning(
        prev.latitude,
        prev.longitude,
        450.0,
        90.0,
        10.0,
      );
      final incoming = TelemetryPoint(
        vesselId: 'AIR-402',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 10),
        latitude: nextPos.latitude,
        longitude: nextPos.longitude,
        reportedSpeedKnots: 450.0,
        headingDegrees: 90.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );

      final result = SpoofingDetector.evaluateTelemetry(prev, incoming);
      expect(result.isSpoofed, isFalse);
      expect(result.driftMeters, lessThan(1.0));
      expect(result.calculatedSpeedKnots, closeTo(450.0, 0.5));
    });

    test('evaluateTelemetry flags aviation speed over 650 knots', () {
      final prev = TelemetryPoint(
        vesselId: 'AIR-402',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 0),
        latitude: 26.5667,
        longitude: 56.2500,
        reportedSpeedKnots: 720.0,
        headingDegrees: 90.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );
      final nextPos = SpoofingDetector.predictDeadReckoning(
        prev.latitude,
        prev.longitude,
        720.0,
        90.0,
        10.0,
      );
      final incoming = TelemetryPoint(
        vesselId: 'AIR-402',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 10),
        latitude: nextPos.latitude,
        longitude: nextPos.longitude,
        reportedSpeedKnots: 720.0,
        headingDegrees: 90.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );

      final result = SpoofingDetector.evaluateTelemetry(prev, incoming);
      expect(result.isSpoofed, isTrue);
      expect(result.calculatedSpeedKnots, greaterThan(650.0));
    });

    test('evaluateTelemetry flags dead-reckoning drift over 500 meters', () {
      final prev = TelemetryPoint(
        vesselId: 'VESSEL-1',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 0),
        latitude: 26.5667,
        longitude: 56.2500,
        reportedSpeedKnots: 20.0,
        headingDegrees: 0.0, // North
        isSpoofed: false,
        driftMeters: 0.0,
      );
      // Vessel actually moved south instead of north over 40s (~411m each way => ~823m drift, ~20 kt speed)
      final oppositePos = SpoofingDetector.predictDeadReckoning(
        prev.latitude,
        prev.longitude,
        20.0,
        180.0,
        40.0,
      );
      final incoming = TelemetryPoint(
        vesselId: 'VESSEL-1',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 40),
        latitude: oppositePos.latitude,
        longitude: oppositePos.longitude,
        reportedSpeedKnots: 20.0,
        headingDegrees: 180.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );

      final result = SpoofingDetector.evaluateTelemetry(prev, incoming);
      expect(result.isSpoofed, isTrue);
      expect(result.calculatedSpeedKnots, lessThan(60.0));
      expect(result.driftMeters, greaterThan(500.0));
      expect(result.severity, equals('LOW'));
    });

    test('evaluateTelemetry flags > 500 m/s GPS jump as CRITICAL', () {
      final prev = TelemetryPoint(
        vesselId: 'AIR-402',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 0),
        latitude: 26.5667,
        longitude: 56.2500,
        reportedSpeedKnots: 450.0,
        headingDegrees: 90.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );
      final incoming = TelemetryPoint(
        vesselId: 'AIR-402',
        timestamp: DateTime.utc(2026, 12, 12, 10, 0, 10),
        latitude: 26.6667, // ~11.1 km in 10s => ~1,111 m/s
        longitude: 56.2500,
        reportedSpeedKnots: 450.0,
        headingDegrees: 90.0,
        isSpoofed: false,
        driftMeters: 0.0,
      );

      final result = SpoofingDetector.evaluateTelemetry(prev, incoming);
      expect(result.isSpoofed, isTrue);
      expect(result.severity, equals('CRITICAL'));
    });
  });
}
