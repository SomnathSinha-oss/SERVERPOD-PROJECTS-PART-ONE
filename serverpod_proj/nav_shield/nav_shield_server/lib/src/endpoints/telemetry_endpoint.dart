import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/digitraffic_ais_service.dart';
import '../services/spoofing_detector.dart';

/// Endpoint for ingesting vessel/aircraft telemetry, running anti-spoofing
/// detection, querying history/alerts, syncing live AIS, and simulating
/// GPS spoof attacks.
class TelemetryEndpoint extends Endpoint {
  final DigitrafficAisService _aisService = DigitrafficAisService();

  /// Evaluates an incoming [TelemetryPoint] against the vessel's latest
  /// trusted baseline (and recent trajectory window for slow drift attacks),
  /// stores the telemetry record, and creates a [SpoofingAlert] when spoofing
  /// is detected.
  Future<TelemetryPoint> ingestTelemetry(
    Session session,
    TelemetryPoint point,
  ) async {
    final incomingUtc = point.timestamp.toUtc();
    final recentTrusted = await TelemetryPoint.db.find(
      session,
      where: (t) =>
          t.vesselId.equals(point.vesselId) & t.isSpoofed.equals(false),
      orderByList: (t) => [
        t.timestamp.desc(),
        t.id.desc(),
      ],
      limit: 6,
    );

    final previousTrusted = recentTrusted.isNotEmpty
        ? recentTrusted.first
        : null;
    var evaluation = SpoofingDetector.evaluateTelemetry(
      previousTrusted,
      point,
    );

    // Detect gradual drift ("frog-boiling") attacks across a 55-second window
    // when single-step deltas stay below 500 m.
    if (!evaluation.isSpoofed && recentTrusted.length > 1) {
      for (final candidate in recentTrusted.skip(1)) {
        final ageSeconds = incomingUtc
            .difference(candidate.timestamp.toUtc())
            .inSeconds;
        if (ageSeconds <= 0 || ageSeconds > 55) continue;

        final headingDiff =
            ((point.headingDegrees - candidate.headingDegrees + 540.0) %
                360.0) -
            180.0;
        final speedDiff =
            (point.reportedSpeedKnots - candidate.reportedSpeedKnots).abs();

        if (headingDiff.abs() <= 15.0 && speedDiff <= 5.0) {
          final windowEval = SpoofingDetector.evaluateTelemetry(
            candidate,
            point,
          );
          if (windowEval.isSpoofed) {
            evaluation = windowEval;
            break;
          }
        }
      }
    }

    final enrichedPoint = point.copyWith(
      id: null,
      timestamp: incomingUtc,
      isSpoofed: evaluation.isSpoofed,
      driftMeters: evaluation.driftMeters,
    );

    final insertedPoint = await TelemetryPoint.db.insertRow(
      session,
      enrichedPoint,
    );

    if (evaluation.isSpoofed) {
      await SpoofingAlert.db.insertRow(
        session,
        SpoofingAlert(
          vesselId: insertedPoint.vesselId,
          detectedAt: DateTime.now().toUtc(),
          severity: evaluation.severity,
          reason: evaluation.reason,
          calculatedSpeedKnots: evaluation.calculatedSpeedKnots,
          driftMeters: evaluation.driftMeters,
          latitude: insertedPoint.latitude,
          longitude: insertedPoint.longitude,
        ),
      );
    }

    return insertedPoint;
  }

  /// Returns the most recent telemetry points for [vesselId], newest first.
  Future<List<TelemetryPoint>> getRecentTelemetry(
    Session session,
    String vesselId, {
    int limit = 50,
  }) async {
    final safeLimit = limit.clamp(1, 1000);
    return TelemetryPoint.db.find(
      session,
      where: (t) => t.vesselId.equals(vesselId),
      orderByList: (t) => [
        t.timestamp.desc(),
        t.id.desc(),
      ],
      limit: safeLimit,
    );
  }

  /// Returns the most recent active spoofing alerts, newest first.
  Future<List<SpoofingAlert>> getActiveAlerts(
    Session session, {
    int limit = 25,
  }) async {
    final safeLimit = limit.clamp(1, 1000);
    return SpoofingAlert.db.find(
      session,
      orderByList: (t) => [
        t.detectedAt.desc(),
        t.id.desc(),
      ],
      limit: safeLimit,
    );
  }

  /// Injects 5 normal dead-reckoning points followed by 2 spoofed GPS-jump
  /// points for [vesselId], returning all 7 persisted telemetry records.
  Future<List<TelemetryPoint>> simulateSpoofAttack(
    Session session,
    String vesselId,
  ) async {
    final latestTrusted = await TelemetryPoint.db.findFirstRow(
      session,
      where: (t) => t.vesselId.equals(vesselId) & t.isSpoofed.equals(false),
      orderByList: (t) => [
        t.timestamp.desc(),
        t.id.desc(),
      ],
    );

    final latestAny = await TelemetryPoint.db.findFirstRow(
      session,
      where: (t) => t.vesselId.equals(vesselId),
      orderByList: (t) => [
        t.timestamp.desc(),
        t.id.desc(),
      ],
    );

    const stepSeconds = 10;
    final defaultSpeedKnots = SpoofingDetector.isAviationCraftId(vesselId)
        ? 420.0
        : 18.0;

    var currentLat = latestTrusted?.latitude ?? 26.5667;
    var currentLon = latestTrusted?.longitude ?? 56.2500;
    final speedKnots =
        (latestTrusted != null && latestTrusted.reportedSpeedKnots > 0)
        ? latestTrusted.reportedSpeedKnots
        : defaultSpeedKnots;
    final headingDegrees = latestTrusted?.headingDegrees ?? 75.0;
    final baseTimestamp =
        (latestAny != null &&
            (latestTrusted == null ||
                latestAny.timestamp.isAfter(latestTrusted.timestamp)))
        ? latestAny.timestamp.toUtc()
        : (latestTrusted?.timestamp.toUtc() ??
              DateTime.now().toUtc().subtract(
                const Duration(seconds: stepSeconds * 7),
              ));
    var currentTime = baseTimestamp;

    final results = <TelemetryPoint>[];

    // Phase 1: 5 normal trajectory points aligned with dead reckoning.
    for (var i = 0; i < 5; i++) {
      currentTime = currentTime.add(const Duration(seconds: stepSeconds));
      if (i > 0 || latestTrusted != null) {
        final deltaFromRef = (i == 0 && latestTrusted != null)
            ? currentTime
                      .difference(latestTrusted.timestamp.toUtc())
                      .inMilliseconds /
                  1000.0
            : stepSeconds.toDouble();
        final nextPos = SpoofingDetector.predictDeadReckoning(
          currentLat,
          currentLon,
          speedKnots,
          headingDegrees,
          deltaFromRef,
        );
        currentLat = nextPos.latitude;
        currentLon = nextPos.longitude;
      }

      final inserted = await ingestTelemetry(
        session,
        TelemetryPoint(
          vesselId: vesselId,
          timestamp: currentTime,
          latitude: currentLat,
          longitude: currentLon,
          reportedSpeedKnots: speedKnots,
          headingDegrees: headingDegrees,
          isSpoofed: false,
          driftMeters: 0.0,
        ),
      );
      results.add(inserted);
    }

    // Phase 2: 2 spoofed GPS-jump points (~20+ km drift) violating kinematics.
    final spoofOffsets = [
      (latDelta: 0.12, lonDelta: 0.15),
      (latDelta: -0.14, lonDelta: 0.18),
    ];

    for (final offset in spoofOffsets) {
      currentTime = currentTime.add(const Duration(seconds: stepSeconds));
      final inserted = await ingestTelemetry(
        session,
        TelemetryPoint(
          vesselId: vesselId,
          timestamp: currentTime,
          latitude: currentLat + offset.latDelta,
          longitude: currentLon + offset.lonDelta,
          reportedSpeedKnots: speedKnots,
          headingDegrees: headingDegrees,
          isSpoofed: false,
          driftMeters: 0.0,
        ),
      );
      results.add(inserted);
    }

    return results;
  }

  /// Simulates a targeted spoofing attack scenario for [vesselId].
  ///
  /// Supported [scenarioType] values:
  /// - `TELEPORT_JUMP`: sudden 15 km coordinate jump in 2 seconds.
  /// - `GRADUAL_DRIFT`: slow 120 m/step dead-reckoning drift that crosses the
  ///   500 m threshold on step 5.
  /// - `SPEED_ANOMALY`: impossible velocity spike (140 knots maritime /
  ///   820 knots aviation).
  Future<List<TelemetryPoint>> simulateScenario(
    Session session,
    String vesselId,
    String scenarioType,
  ) async {
    final normalizedScenario = scenarioType.trim().toUpperCase();
    final latestTrusted = await TelemetryPoint.db.findFirstRow(
      session,
      where: (t) => t.vesselId.equals(vesselId) & t.isSpoofed.equals(false),
      orderByList: (t) => [
        t.timestamp.desc(),
        t.id.desc(),
      ],
    );

    final latestAny = await TelemetryPoint.db.findFirstRow(
      session,
      where: (t) => t.vesselId.equals(vesselId),
      orderByList: (t) => [
        t.timestamp.desc(),
        t.id.desc(),
      ],
    );

    final isAviation = SpoofingDetector.isAviationCraftId(vesselId);
    final baseSpeedKnots =
        (latestTrusted != null && latestTrusted.reportedSpeedKnots > 0)
        ? latestTrusted.reportedSpeedKnots
        : (isAviation ? 420.0 : 18.0);
    final headingDegrees = latestTrusted?.headingDegrees ?? 75.0;
    var currentTime =
        (latestAny != null &&
            (latestTrusted == null ||
                latestAny.timestamp.isAfter(latestTrusted.timestamp)))
        ? latestAny.timestamp.toUtc()
        : (latestTrusted?.timestamp.toUtc() ??
              DateTime.now().toUtc().subtract(const Duration(seconds: 70)));

    var anchorLat = latestTrusted?.latitude ?? 26.5667;
    var anchorLon = latestTrusted?.longitude ?? 56.2500;
    final results = <TelemetryPoint>[];

    // Ensure a fresh nominal baseline point aligned with dead reckoning.
    if (latestTrusted == null) {
      final baseline = await ingestTelemetry(
        session,
        TelemetryPoint(
          vesselId: vesselId,
          timestamp: currentTime,
          latitude: anchorLat,
          longitude: anchorLon,
          reportedSpeedKnots: baseSpeedKnots,
          headingDegrees: headingDegrees,
          isSpoofed: false,
          driftMeters: 0.0,
        ),
      );
      results.add(baseline);
    } else {
      currentTime = currentTime.add(const Duration(seconds: 10));
      final deltaFromRef =
          currentTime
              .difference(latestTrusted.timestamp.toUtc())
              .inMilliseconds /
          1000.0;
      final aligned = SpoofingDetector.predictDeadReckoning(
        anchorLat,
        anchorLon,
        baseSpeedKnots,
        headingDegrees,
        deltaFromRef,
      );
      anchorLat = aligned.latitude;
      anchorLon = aligned.longitude;
      final baseline = await ingestTelemetry(
        session,
        TelemetryPoint(
          vesselId: vesselId,
          timestamp: currentTime,
          latitude: anchorLat,
          longitude: anchorLon,
          reportedSpeedKnots: baseSpeedKnots,
          headingDegrees: headingDegrees,
          isSpoofed: false,
          driftMeters: 0.0,
        ),
      );
      results.add(baseline);
    }

    switch (normalizedScenario) {
      case 'TELEPORT_JUMP':
        // Sudden 15 km coordinate jump in 2 seconds (7,500 m/s).
        currentTime = currentTime.add(const Duration(seconds: 2));
        final jumpSpeedKnots =
            (15000.0 / 2.0) * SpoofingDetector.metersPerSecondToKnots;
        final jumpedPos = SpoofingDetector.predictDeadReckoning(
          anchorLat,
          anchorLon,
          jumpSpeedKnots,
          (headingDegrees + 60.0) % 360.0,
          2.0,
        );
        final spoofPoint = await ingestTelemetry(
          session,
          TelemetryPoint(
            vesselId: vesselId,
            timestamp: currentTime,
            latitude: jumpedPos.latitude,
            longitude: jumpedPos.longitude,
            reportedSpeedKnots: baseSpeedKnots,
            headingDegrees: headingDegrees,
            isSpoofed: false,
            driftMeters: 0.0,
          ),
        );
        results.add(spoofPoint);
        return results;

      case 'GRADUAL_DRIFT':
        // Slow 120 m/step dead-reckoning drift crossing 500 m on step 5 (600 m).
        const stepSeconds = 10.0;
        const driftPerStepMeters = 120.0;
        final perpendicularHeading = (headingDegrees + 90.0) % 360.0;

        for (var step = 1; step <= 5; step++) {
          currentTime = currentTime.add(
            Duration(seconds: stepSeconds.toInt()),
          );
          final expectedPos = SpoofingDetector.predictDeadReckoning(
            anchorLat,
            anchorLon,
            baseSpeedKnots,
            headingDegrees,
            stepSeconds * step,
          );
          final cumulativeDriftMeters = driftPerStepMeters * step;
          final driftedPos = SpoofingDetector.predictDeadReckoning(
            expectedPos.latitude,
            expectedPos.longitude,
            cumulativeDriftMeters * SpoofingDetector.metersPerSecondToKnots,
            perpendicularHeading,
            1.0,
          );

          final point = await ingestTelemetry(
            session,
            TelemetryPoint(
              vesselId: vesselId,
              timestamp: currentTime,
              latitude: driftedPos.latitude,
              longitude: driftedPos.longitude,
              reportedSpeedKnots: baseSpeedKnots,
              headingDegrees: headingDegrees,
              isSpoofed: false,
              driftMeters: 0.0,
            ),
          );
          results.add(point);
        }
        return results;

      case 'SPEED_ANOMALY':
        // Impossible velocity spike: 140 kt maritime / 820 kt aviation.
        const stepSeconds = 10.0;
        final anomalyKnots = isAviation ? 820.0 : 140.0;
        currentTime = currentTime.add(Duration(seconds: stepSeconds.toInt()));
        final spikedPos = SpoofingDetector.predictDeadReckoning(
          anchorLat,
          anchorLon,
          anomalyKnots,
          headingDegrees,
          stepSeconds,
        );
        final spikePoint = await ingestTelemetry(
          session,
          TelemetryPoint(
            vesselId: vesselId,
            timestamp: currentTime,
            latitude: spikedPos.latitude,
            longitude: spikedPos.longitude,
            reportedSpeedKnots: baseSpeedKnots,
            headingDegrees: headingDegrees,
            isSpoofed: false,
            driftMeters: 0.0,
          ),
        );
        results.add(spikePoint);
        return results;

      default:
        throw ArgumentError.value(
          scenarioType,
          'scenarioType',
          'Supported scenarios: TELEPORT_JUMP, GRADUAL_DRIFT, SPEED_ANOMALY',
        );
    }
  }

  /// Deletes all persisted telemetry points and spoofing alerts for [vesselId],
  /// returning the total number of deleted database rows.
  Future<int> clearTrack(Session session, String vesselId) async {
    final deletedPoints = await TelemetryPoint.db.deleteWhere(
      session,
      where: (t) => t.vesselId.equals(vesselId),
    );
    final deletedAlerts = await SpoofingAlert.db.deleteWhere(
      session,
      where: (t) => t.vesselId.equals(vesselId),
    );
    return deletedPoints.length + deletedAlerts.length;
  }

  /// Fetches live moving vessels from Fintraffic Digitraffic Marine AIS,
  /// evaluates each point with [SpoofingDetector], persists evaluated
  /// [TelemetryPoint] rows (and [SpoofingAlert] rows when flagged) to
  /// PostgreSQL, and returns the resulting points.
  Future<List<TelemetryPoint>> syncLiveBalticShips(
    Session session, {
    int limit = 5,
  }) async {
    final safeLimit = limit.clamp(1, 25);
    final incomingShips = await _aisService.fetchMovingVessels(
      limit: safeLimit,
    );

    final results = <TelemetryPoint>[];
    for (final shipPoint in incomingShips) {
      final latestExisting = await TelemetryPoint.db.findFirstRow(
        session,
        where: (t) => t.vesselId.equals(shipPoint.vesselId),
        orderByList: (t) => [
          t.timestamp.desc(),
          t.id.desc(),
        ],
      );

      // Avoid duplicate inserts or overwriting newer simulated spoof demos
      // when Digitraffic returns an unchanged external timestamp.
      if (latestExisting != null &&
          !shipPoint.timestamp.toUtc().isAfter(
            latestExisting.timestamp.toUtc(),
          )) {
        results.add(latestExisting);
        continue;
      }

      final persisted = await ingestTelemetry(session, shipPoint);
      results.add(persisted);
    }

    return results;
  }
}
