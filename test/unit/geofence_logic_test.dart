import 'package:flutter_test/flutter_test.dart';

// Pure logic helper under test matching app logic
bool isInsideGeofence({
  required double distanceMeters,
  required double radiusMeters,
}) {
  return distanceMeters <= radiusMeters;
}

void main() {
  group('Geofence Math & Threshold Logic Tests', () {
    const double radius = 50.0;

    test('returns true when strictly inside threshold', () {
      expect(
        isInsideGeofence(distanceMeters: 0.0, radiusMeters: radius),
        isTrue,
      );
      expect(
        isInsideGeofence(distanceMeters: 25.0, radiusMeters: radius),
        isTrue,
      );
      expect(
        isInsideGeofence(distanceMeters: 49.99, radiusMeters: radius),
        isTrue,
      );
    });

    test('returns true on exact boundary threshold', () {
      expect(
        isInsideGeofence(distanceMeters: 50.0, radiusMeters: radius),
        isTrue,
      );
    });

    test('returns false when strictly outside threshold', () {
      expect(
        isInsideGeofence(distanceMeters: 50.001, radiusMeters: radius),
        isFalse,
      );
      expect(
        isInsideGeofence(distanceMeters: 100.0, radiusMeters: radius),
        isFalse,
      );
    });
  });
}
