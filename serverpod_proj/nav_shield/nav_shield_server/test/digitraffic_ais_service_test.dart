import 'package:nav_shield_server/src/services/digitraffic_ais_service.dart';
import 'package:test/test.dart';

void main() {
  group('DigitrafficAisService.parseGeoJson', () {
    test(
      'parses moving vessels (sog > 2.0), maps [lon, lat], and formats MMSI',
      () {
        final sampleGeoJson = <String, dynamic>{
          'type': 'FeatureCollection',
          'features': [
            {
              'type': 'Feature',
              'mmsi': 230985490,
              'geometry': {
                'type': 'Point',
                'coordinates': [24.9384, 60.1699],
              },
              'properties': {
                'sog': 14.2,
                'cog': 123.4,
                'heading': 125,
                'timestampExternal': 1765536000000,
              },
            },
            {
              'type': 'Feature',
              'mmsi': 230000001,
              'geometry': {
                'type': 'Point',
                'coordinates': [25.1000, 60.2000],
              },
              'properties': {
                'sog': 0.8, // Anchored/slow, should be filtered out
                'cog': 90.0,
                'heading': 511,
                'timestampExternal': 1765536005000,
              },
            },
            {
              'type': 'Feature',
              'mmsi': 230999888,
              'geometry': {
                'type': 'Point',
                'coordinates': [21.6512, 61.1277],
              },
              'properties': {
                'sog': 11.7,
                'cog': 210.5,
                'heading': 511, // Unavailable; should fall back to cog
                'timestampExternal': 1765536010000,
              },
            },
          ],
        };

        final points = DigitrafficAisService.parseGeoJson(
          sampleGeoJson,
          limit: 5,
        );

        expect(points, hasLength(2));
        // Sorted newest first.
        expect(points[0].vesselId, equals('MMSI-230999888'));
        expect(points[0].latitude, closeTo(61.1277, 1e-6));
        expect(points[0].longitude, closeTo(21.6512, 1e-6));
        expect(points[0].reportedSpeedKnots, closeTo(11.7, 1e-6));
        expect(points[0].headingDegrees, closeTo(210.5, 1e-6));

        expect(points[1].vesselId, equals('MMSI-230985490'));
        expect(points[1].latitude, closeTo(60.1699, 1e-6));
        expect(points[1].longitude, closeTo(24.9384, 1e-6));
        expect(points[1].headingDegrees, closeTo(125.0, 1e-6));
      },
    );

    test('filters by targetMmsi and respects limit', () {
      final sampleGeoJson = <String, dynamic>{
        'type': 'FeatureCollection',
        'features': [
          for (var i = 0; i < 10; i++)
            {
              'type': 'Feature',
              'mmsi': 230100000 + i,
              'geometry': {
                'type': 'Point',
                'coordinates': [20.0 + i * 0.1, 59.0 + i * 0.1],
              },
              'properties': {
                'sog': 10.0 + i,
                'cog': 45.0,
                'heading': 45,
                'timestampExternal': 1765536000000 + i * 1000,
              },
            },
        ],
      };

      final limited = DigitrafficAisService.parseGeoJson(
        sampleGeoJson,
        limit: 5,
      );
      expect(limited, hasLength(5));

      final targeted = DigitrafficAisService.parseGeoJson(
        sampleGeoJson,
        targetMmsi: 230100003,
      );
      expect(targeted, hasLength(1));
      expect(targeted.first.vesselId, equals('MMSI-230100003'));
    });
  });
}
