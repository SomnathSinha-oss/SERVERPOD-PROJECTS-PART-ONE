import 'dart:math' as math;

import '../generated/protocol.dart';

/// Result of evaluating an incoming telemetry point against a prior baseline.
class SpoofingEvaluationResult {
  /// Creates a [SpoofingEvaluationResult].
  const SpoofingEvaluationResult({
    required this.isSpoofed,
    required this.severity,
    required this.driftMeters,
    required this.calculatedSpeedKnots,
    required this.reason,
  });

  /// Whether GPS spoofing was detected.
  final bool isSpoofed;

  /// Alert severity level: `LOW`, `MEDIUM`, or `CRITICAL`.
  final String severity;

  /// Distance in meters between dead-reckoning prediction and reported position.
  final double driftMeters;

  /// Implied ground speed in knots between the previous and incoming points.
  final double calculatedSpeedKnots;

  /// Human-readable summary of the evaluation outcome.
  final String reason;
}

/// Anti-GPS spoofing detection engine using Haversine kinematics and dead reckoning.
class SpoofingDetector {
  const SpoofingDetector._();

  /// Mean spherical Earth radius in meters.
  static const double earthRadiusMeters = 6371000.0;

  /// Conversion factor from knots (nautical miles per hour) to meters per second.
  static const double knotsToMetersPerSecond = 1852.0 / 3600.0;

  /// Conversion factor from meters per second to knots.
  static const double metersPerSecondToKnots = 3600.0 / 1852.0;

  /// Maximum physically plausible speed for maritime vessels in knots.
  static const double maxMaritimeSpeedKnots = 60.0;

  /// Maximum physically plausible speed for aviation craft in knots.
  static const double maxAviationSpeedKnots = 650.0;

  /// Instantaneous jump speed threshold in meters per second.
  static const double maxJumpSpeedMetersPerSecond = 500.0;

  /// Maximum acceptable dead-reckoning drift in meters.
  static const double maxDriftMeters = 500.0;

  /// Computes great-circle distance in meters between two WGS-84 coordinates.
  static double haversineDistanceMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    final lat1Rad = _degreesToRadians(lat1);
    final lat2Rad = _degreesToRadians(lat2);
    final deltaLat = _degreesToRadians(lat2 - lat1);
    final deltaLon = _degreesToRadians(lon2 - lon1);

    final sinHalfLat = math.sin(deltaLat / 2.0);
    final sinHalfLon = math.sin(deltaLon / 2.0);

    final a =
        (sinHalfLat * sinHalfLat) +
        math.cos(lat1Rad) * math.cos(lat2Rad) * (sinHalfLon * sinHalfLon);
    final clampedA = a.clamp(0.0, 1.0);
    final c = 2.0 * math.atan2(math.sqrt(clampedA), math.sqrt(1.0 - clampedA));

    return earthRadiusMeters * c;
  }

  /// Predicts the expected coordinate after [deltaSeconds] using spherical dead reckoning.
  static ({double latitude, double longitude}) predictDeadReckoning(
    double prevLat,
    double prevLon,
    double speedKnots,
    double headingDegrees,
    double deltaSeconds,
  ) {
    if (deltaSeconds <= 0.0 || speedKnots == 0.0) {
      return (latitude: prevLat, longitude: prevLon);
    }

    final distanceMeters = speedKnots * knotsToMetersPerSecond * deltaSeconds;
    final angularDistance = distanceMeters / earthRadiusMeters;

    final lat1Rad = _degreesToRadians(prevLat);
    final lon1Rad = _degreesToRadians(prevLon);
    final bearingRad = _degreesToRadians(headingDegrees);

    final sinLat1 = math.sin(lat1Rad);
    final cosLat1 = math.cos(lat1Rad);
    final sinAng = math.sin(angularDistance);
    final cosAng = math.cos(angularDistance);

    final lat2Rad = math.asin(
      (sinLat1 * cosAng + cosLat1 * sinAng * math.cos(bearingRad)).clamp(
        -1.0,
        1.0,
      ),
    );

    final lon2Rad =
        lon1Rad +
        math.atan2(
          math.sin(bearingRad) * sinAng * cosLat1,
          cosAng - sinLat1 * math.sin(lat2Rad),
        );

    final predictedLat = _radiansToDegrees(lat2Rad);
    final predictedLon = _normalizeLongitude(_radiansToDegrees(lon2Rad));

    return (latitude: predictedLat, longitude: predictedLon);
  }

  /// Evaluates [incomingPoint] against [previousPoint] for GPS spoofing indicators.
  ///
  /// Flags spoofing if implied speed exceeds physical limits (`> 60` knots
  /// maritime / `> 650` knots aviation, or `> 500 m/s` jump), or if
  /// dead-reckoning drift exceeds `500` meters.
  static SpoofingEvaluationResult evaluateTelemetry(
    TelemetryPoint? previousPoint,
    TelemetryPoint incomingPoint, {
    bool? isAviation,
  }) {
    if (previousPoint == null) {
      return SpoofingEvaluationResult(
        isSpoofed: false,
        severity: 'LOW',
        driftMeters: 0.0,
        calculatedSpeedKnots: incomingPoint.reportedSpeedKnots,
        reason: 'Initial telemetry baseline established.',
      );
    }

    final deltaSeconds =
        incomingPoint.timestamp
            .difference(previousPoint.timestamp)
            .inMicroseconds /
        1000000.0;

    final distanceMeters = haversineDistanceMeters(
      previousPoint.latitude,
      previousPoint.longitude,
      incomingPoint.latitude,
      incomingPoint.longitude,
    );

    if (deltaSeconds <= 0.0) {
      if (deltaSeconds == 0.0 && distanceMeters <= 1.0) {
        return SpoofingEvaluationResult(
          isSpoofed: false,
          severity: 'LOW',
          driftMeters: distanceMeters,
          calculatedSpeedKnots: incomingPoint.reportedSpeedKnots,
          reason: 'Zero-delta telemetry within positional tolerance.',
        );
      }

      // Treat instantaneous or out-of-order jumps with spatial displacement as critical.
      final effectiveSeconds = deltaSeconds == 0.0 ? 1.0 : deltaSeconds.abs();
      final calculatedSpeedKnots =
          (distanceMeters / effectiveSeconds) * metersPerSecondToKnots;
      return SpoofingEvaluationResult(
        isSpoofed: true,
        severity: 'CRITICAL',
        driftMeters: distanceMeters,
        calculatedSpeedKnots: calculatedSpeedKnots,
        reason:
            'Non-monotonic timestamp delta (${deltaSeconds.toStringAsFixed(2)} s) '
            'with ${distanceMeters.toStringAsFixed(1)} m spatial jump.',
      );
    }

    final aviation =
        isAviation ??
        _isAviationCraft(
          incomingPoint.vesselId,
          baselineSpeedKnots: previousPoint.reportedSpeedKnots,
        );
    final speedLimitKnots = aviation
        ? maxAviationSpeedKnots
        : maxMaritimeSpeedKnots;

    final impliedSpeedMps = distanceMeters / deltaSeconds;
    final calculatedSpeedKnots = impliedSpeedMps * metersPerSecondToKnots;

    final predicted = predictDeadReckoning(
      previousPoint.latitude,
      previousPoint.longitude,
      previousPoint.reportedSpeedKnots,
      previousPoint.headingDegrees,
      deltaSeconds,
    );
    final driftMeters = haversineDistanceMeters(
      predicted.latitude,
      predicted.longitude,
      incomingPoint.latitude,
      incomingPoint.longitude,
    );

    final jumpExceeded = impliedSpeedMps > maxJumpSpeedMetersPerSecond;
    final speedLimitExceeded = calculatedSpeedKnots > speedLimitKnots;
    final driftExceeded = driftMeters > maxDriftMeters;
    final isSpoofed = jumpExceeded || speedLimitExceeded || driftExceeded;

    if (!isSpoofed) {
      return SpoofingEvaluationResult(
        isSpoofed: false,
        severity: 'LOW',
        driftMeters: driftMeters,
        calculatedSpeedKnots: calculatedSpeedKnots,
        reason: 'Telemetry nominal within physical and dead-reckoning bounds.',
      );
    }

    final reasons = <String>[
      if (jumpExceeded)
        'Implied velocity ${impliedSpeedMps.toStringAsFixed(1)} m/s exceeds '
            '${maxJumpSpeedMetersPerSecond.toStringAsFixed(0)} m/s jump limit',
      if (speedLimitExceeded)
        'Calculated speed ${calculatedSpeedKnots.toStringAsFixed(1)} kt exceeds '
            '${aviation ? 'aviation' : 'maritime'} limit of '
            '${speedLimitKnots.toStringAsFixed(0)} kt',
      if (driftExceeded)
        'Dead-reckoning drift ${driftMeters.toStringAsFixed(1)} m exceeds '
            '${maxDriftMeters.toStringAsFixed(0)} m threshold',
    ];

    final String severity;
    if (jumpExceeded ||
        calculatedSpeedKnots > speedLimitKnots * 2.0 ||
        driftMeters > 5000.0) {
      severity = 'CRITICAL';
    } else if (speedLimitExceeded || driftMeters > 1500.0) {
      severity = 'MEDIUM';
    } else {
      severity = 'LOW';
    }

    return SpoofingEvaluationResult(
      isSpoofed: true,
      severity: severity,
      driftMeters: driftMeters,
      calculatedSpeedKnots: calculatedSpeedKnots,
      reason: '${reasons.join('; ')}.',
    );
  }

  /// Returns `true` if [vesselId] matches common aviation callsign/prefix patterns.
  static bool isAviationCraftId(String vesselId) {
    final normalized = vesselId.toUpperCase();
    const aviationTokens = [
      'AIR',
      'FLT',
      'FLIGHT',
      'JET',
      'PLANE',
      'ACFT',
      'UAV',
      'HELI',
      'AV-',
      'AV_',
      'BOEING',
      'AIRBUS',
    ];
    return aviationTokens.any(normalized.contains);
  }

  static bool _isAviationCraft(
    String vesselId, {
    required double baselineSpeedKnots,
  }) {
    if (isAviationCraftId(vesselId)) {
      return true;
    }

    final normalized = vesselId.toUpperCase();
    const maritimeTokens = [
      'VESSEL',
      'SHIP',
      'MV-',
      'MV_',
      'IMO',
      'BOAT',
      'TANKER',
      'CARGO',
      'NAVAL',
    ];
    if (maritimeTokens.any(normalized.contains)) {
      return false;
    }

    return baselineSpeedKnots > maxMaritimeSpeedKnots &&
        baselineSpeedKnots <= maxAviationSpeedKnots;
  }

  static double _degreesToRadians(double degrees) =>
      degrees * (math.pi / 180.0);

  static double _radiansToDegrees(double radians) =>
      radians * (180.0 / math.pi);

  static double _normalizeLongitude(double longitude) {
    final normalized = ((longitude + 180.0) % 360.0 + 360.0) % 360.0 - 180.0;
    return normalized == -180.0 && longitude > 0 ? 180.0 : normalized;
  }
}
