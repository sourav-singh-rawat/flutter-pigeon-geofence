import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/location_api.g.dart',
    // 1. Point the output to the new location_api subfolder:
    kotlinOut: 'android/app/src/main/kotlin/com/example/gps_geofence/location_api/LocationApi.g.kt',
    // 2. Match the new package structure:
    kotlinOptions: KotlinOptions(
      package: 'com.example.gps_geofence.location_api',
    ),
    swiftOut: 'ios/Runner/LocationApi.g.swift',
  ),
)
enum PermissionStatus { granted, denied, permanentlyDenied }

class GpsPoint {
  GpsPoint({
    required this.latitude,
    required this.longitude,
    required this.speedMps,
    required this.timestampMs,
  });

  double latitude;
  double longitude;
  double speedMps;
  int timestampMs;
}

// 1. One-shot commands (Dart -> Native)
@HostApi()
abstract class LocationControlApi {
  @async
  PermissionStatus requestPermission();

  @async
  GpsPoint? getLastKnownLocation();
}

// 2. Continuous GPS stream (Native -> Dart)
@EventChannelApi()
abstract class LocationStreamApi {
  GpsPoint streamLocationUpdates();
}

// 3. Stateful native object (Mirrored in Dart)
@ProxyApi()
abstract class NativeGeofence {
  NativeGeofence({
    required double targetLat,
    required double targetLng,
    required double radiusMeters,
  });

  double distanceToTarget(double currentLat, double currentLng);
  bool isInsideZone(double currentLat, double currentLng);
}
