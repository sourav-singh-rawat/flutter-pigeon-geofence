import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'src/location_api.g.dart';
import 'widgets/coordinates_card.dart';
import 'widgets/geofence_status_badge.dart';
import 'widgets/target_fence_card.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final LocationControlApi _controlApi = LocationControlApi();
  late final Stream<GpsPoint> _locationStream;

  NativeGeofence? _fence;
  GpsPoint? _targetPoint;
  GpsPoint? _currentPoint;
  double? _distanceMeters;
  final double _fenceRadiusMeters = 50.0;

  @override
  void initState() {
    super.initState();
    _locationStream = streamLocationUpdates();
    _initLocation();
  }

  Future<void> _initLocation() async {
    try {
      final status = await _controlApi.requestPermission();
      if (status == PermissionStatus.granted) {
        final lastPoint = await _controlApi.getLastKnownLocation();
        if (mounted && lastPoint != null) {
          setState(() {
            _currentPoint = lastPoint;
          });
        }
      }
    } catch (e) {
      debugPrint('Error initializing location: $e');
    }
  }

  void _dropPin() {
    if (_currentPoint == null) return;

    final current = _currentPoint!;
    final fence = NativeGeofence(
      targetLat: current.latitude,
      targetLng: current.longitude,
      radiusMeters: _fenceRadiusMeters,
    );

    setState(() {
      _fence = fence;
      _targetPoint = current;
      _distanceMeters = 0.0;
    });
  }

  void _clearPin() {
    setState(() {
      // Setting _fence to null drops the Dart proxy reference, allowing
      // Pigeon's PigeonInstanceManager Finalizer to automatically dispose
      // the native NativeGeofence instance without a manual dispose() call.
      _fence = null;
      _targetPoint = null;
      _distanceMeters = null;
    });
  }

  Future<void> _updateDistance(GpsPoint point) async {
    if (_fence != null) {
      try {
        final distance = await _fence!.distanceToTarget(
          point.latitude,
          point.longitude,
        );
        if (mounted) {
          setState(() {
            _currentPoint = point;
            _distanceMeters = distance;
          });
        }
      } catch (e) {
        debugPrint('Error calculating distance: $e');
      }
    } else {
      if (mounted) {
        setState(() {
          _currentPoint = point;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: StreamBuilder<GpsPoint>(
        stream: _locationStream,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final point = snapshot.data!;
            // Trigger distance check when new point arrives
            if (_currentPoint?.timestampMs != point.timestampMs) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _updateDistance(point);
              });
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 20.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: GeofenceStatusBadge(
                    hasFence: _fence != null,
                    distanceMeters: _distanceMeters,
                    radiusMeters: _fenceRadiusMeters,
                  ),
                ),
                const SizedBox(height: 20),
                CoordinatesCard(point: _currentPoint),
                const SizedBox(height: 16),
                TargetFenceCard(
                  targetPoint: _targetPoint,
                  radiusMeters: _fenceRadiusMeters,
                  onDropPin: _dropPin,
                  onClearPin: _clearPin,
                  canDropPin: _currentPoint != null,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
