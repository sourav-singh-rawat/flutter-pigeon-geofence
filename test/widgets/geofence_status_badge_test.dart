import 'package:flutter_test/flutter_test.dart';
import 'package:gps_geofence/widgets/geofence_status_badge.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrapWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('GeofenceStatusBadge Tests', () {
    testWidgets('shows NO ACTIVE GEOFENCE when hasFence is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          const GeofenceStatusBadge(
            hasFence: false,
            distanceMeters: null,
            radiusMeters: 50.0,
          ),
        ),
      );

      expect(find.text('NO ACTIVE GEOFENCE'), findsOneWidget);
      expect(find.byIcon(Icons.location_off_outlined), findsOneWidget);
      expect(find.textContaining('Distance to target'), findsNothing);
    });

    testWidgets('shows INSIDE ZONE when distance is within radius', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          const GeofenceStatusBadge(
            hasFence: true,
            distanceMeters: 30.5,
            radiusMeters: 50.0,
          ),
        ),
      );

      expect(find.text('INSIDE ZONE'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      expect(
        find.text('Distance to target: 30.5 m (Radius: 50 m)'),
        findsOneWidget,
      );
    });

    testWidgets(
      'shows INSIDE ZONE when distance is exactly on radius boundary',
      (tester) async {
        await tester.pumpWidget(
          wrapWidget(
            const GeofenceStatusBadge(
              hasFence: true,
              distanceMeters: 50.0,
              radiusMeters: 50.0,
            ),
          ),
        );

        expect(find.text('INSIDE ZONE'), findsOneWidget);
      },
    );

    testWidgets('shows OUTSIDE ZONE when distance exceeds radius', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          const GeofenceStatusBadge(
            hasFence: true,
            distanceMeters: 50.1,
            radiusMeters: 50.0,
          ),
        ),
      );

      expect(find.text('OUTSIDE ZONE'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
      expect(
        find.text('Distance to target: 50.1 m (Radius: 50 m)'),
        findsOneWidget,
      );
    });
  });
}
