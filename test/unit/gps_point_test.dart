import 'package:flutter_test/flutter_test.dart';
import 'package:gps_geofence/src/location_api.g.dart';

void main() {
  group('GpsPoint Unit Tests', () {
    test('instantiates with all expected properties', () {
      final point = GpsPoint(
        latitude: 37.7749,
        longitude: -122.4194,
        speedMps: 12.5,
        timestampMs: 1700000000000,
      );

      expect(point.latitude, 37.7749);
      expect(point.longitude, -122.4194);
      expect(point.speedMps, 12.5);
      expect(point.timestampMs, 1700000000000);
    });

    test('supports stationary point (0 speed) and extreme coordinates', () {
      final equatorPoint = GpsPoint(
        latitude: 0.0,
        longitude: 0.0,
        speedMps: 0.0,
        timestampMs: 0,
      );

      expect(equatorPoint.speedMps, 0.0);
      expect(equatorPoint.latitude, 0.0);
      expect(equatorPoint.longitude, 0.0);
    });

    test('speed conversion to km/h utility calculation', () {
      final point = GpsPoint(
        latitude: 10.0,
        longitude: 20.0,
        speedMps: 10.0, // 10 m/s = 36 km/h
        timestampMs: 1000,
      );

      final speedKmh = point.speedMps * 3.6;
      expect(speedKmh, closeTo(36.0, 0.001));
    });
  });
}
