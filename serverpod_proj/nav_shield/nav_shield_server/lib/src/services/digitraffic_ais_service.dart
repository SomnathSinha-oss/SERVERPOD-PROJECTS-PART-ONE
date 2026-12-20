import 'dart:convert';
import 'dart:io';

import '../generated/protocol.dart';

/// Client for Fintraffic's open Digitraffic Marine AIS REST API.
class DigitrafficAisService {
  /// Creates a [DigitrafficAisService].
  DigitrafficAisService({
    HttpClient Function()? httpClientFactory,
  }) : _httpClientFactory = httpClientFactory ?? HttpClient.new;

  /// Digitraffic Marine AIS live locations GeoJSON endpoint.
  static final Uri locationsUri = Uri.parse(
    'https://meri.digitraffic.fi/api/ais/v1/locations',
  );

  /// User-Agent / identification header required by Digitraffic API policy.
  static const String digitrafficUserHeader = 'NavShield/1.0';

  final HttpClient Function() _httpClientFactory;

  /// Fetches actively moving vessels (`sog > 2.0` knots) from Digitraffic AIS,
  /// returning at most [limit] [TelemetryPoint] records ordered by freshest
  /// external timestamp.
  Future<List<TelemetryPoint>> fetchMovingVessels({
    int limit = 5,
    int? targetMmsi,
  }) async {
    final client = _httpClientFactory()
      ..autoUncompress = true
      ..connectionTimeout = const Duration(seconds: 10);

    try {
      final request = await client.getUrl(locationsUri);
      request.headers.set(HttpHeaders.acceptEncodingHeader, 'gzip');
      request.headers.set('Digitraffic-User', digitrafficUserHeader);
      request.headers.set(HttpHeaders.acceptHeader, 'application/geo+json');

      final response = await request.close().timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode != HttpStatus.ok) {
        throw HttpException(
          'Digitraffic AIS returned HTTP ${response.statusCode}',
          uri: locationsUri,
        );
      }

      final body = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected GeoJSON FeatureCollection map');
      }

      return parseGeoJson(
        decoded,
        limit: limit,
        targetMmsi: targetMmsi,
      );
    } finally {
      client.close(force: true);
    }
  }

  /// Parses a Digitraffic GeoJSON `FeatureCollection` into moving vessel
  /// [TelemetryPoint] records (`sog > 2.0` knots).
  static List<TelemetryPoint> parseGeoJson(
    Map<String, dynamic> geoJson, {
    int limit = 5,
    int? targetMmsi,
  }) {
    final features = geoJson['features'];
    if (features is! List) return const [];

    final parsed = <TelemetryPoint>[];
    for (final rawFeature in features) {
      if (rawFeature is! Map) continue;
      final point = _parseFeature(
        rawFeature.cast<String, dynamic>(),
        targetMmsi: targetMmsi,
      );
      if (point != null) {
        parsed.add(point);
      }
    }

    parsed.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final safeLimit = limit.clamp(1, 50);
    if (parsed.length <= safeLimit) return parsed;
    return parsed.sublist(0, safeLimit);
  }

  static TelemetryPoint? _parseFeature(
    Map<String, dynamic> feature, {
    int? targetMmsi,
  }) {
    final properties = feature['properties'];
    final geometry = feature['geometry'];
    if (properties is! Map || geometry is! Map) return null;

    final rawMmsi = feature['mmsi'] ?? properties['mmsi'];
    final mmsi = _asInt(rawMmsi);
    if (mmsi == null || mmsi <= 0) return null;
    if (targetMmsi != null && mmsi != targetMmsi) return null;

    final coordinates = geometry['coordinates'];
    if (coordinates is! List || coordinates.length < 2) return null;

    // GeoJSON coordinates are [longitude, latitude].
    final lon = _asDouble(coordinates[0]);
    final lat = _asDouble(coordinates[1]);
    if (lat == null || lon == null) return null;
    if (lat < -90.0 || lat > 90.0 || lon < -180.0 || lon > 180.0) return null;
    if (lat == 0.0 && lon == 0.0) return null;

    final sog = _asDouble(properties['sog']);
    if (sog == null || sog <= 2.0) return null;

    // AIS heading uses 511 when unavailable; fall back to COG (0..359.9).
    final rawHeading = _asDouble(properties['heading']);
    final rawCog = _asDouble(properties['cog']);
    final double headingDegrees;
    if (rawHeading != null && rawHeading >= 0.0 && rawHeading < 360.0) {
      headingDegrees = rawHeading;
    } else if (rawCog != null && rawCog >= 0.0 && rawCog < 360.0) {
      headingDegrees = rawCog;
    } else {
      headingDegrees = 0.0;
    }

    final epochMs = _asInt(properties['timestampExternal']);
    final timestamp = (epochMs != null && epochMs > 0)
        ? DateTime.fromMillisecondsSinceEpoch(epochMs, isUtc: true)
        : DateTime.now().toUtc();

    return TelemetryPoint(
      vesselId: 'MMSI-$mmsi',
      timestamp: timestamp,
      latitude: lat,
      longitude: lon,
      reportedSpeedKnots: sog,
      headingDegrees: headingDegrees,
      isSpoofed: false,
      driftMeters: 0.0,
    );
  }

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(Object? value) {
    if (value is double) return value.isFinite ? value : null;
    if (value is int) return value.toDouble();
    if (value is num) {
      final d = value.toDouble();
      return d.isFinite ? d : null;
    }
    if (value is String) {
      final d = double.tryParse(value);
      return (d != null && d.isFinite) ? d : null;
    }
    return null;
  }
}
