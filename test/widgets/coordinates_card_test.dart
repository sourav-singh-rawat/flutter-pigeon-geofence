import 'package:flutter_test/flutter_test.dart';
import 'package:gps_geofence/src/location_api.g.dart';
import 'package:gps_geofence/widgets/coordinates_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrapWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('CoordinatesCard Tests', () {
    testWidgets('renders loading state when point is null', (tester) async {
      await tester.pumpWidget(wrapWidget(const CoordinatesCard(point: null)));

      expect(find.text('Waiting for GPS coordinates...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets(
      'renders telemetry values with correct formatting when point is provided',
      (tester) async {
        final point = GpsPoint(
          latitude: 37.4219999,
          longitude: -122.0840575,
          speedMps: 4.567,
          timestampMs: 1700000000000,
        );

        await tester.pumpWidget(wrapWidget(CoordinatesCard(point: point)));

        expect(find.text('Live GPS Telemetry'), findsOneWidget);
        expect(find.text('37.422000'), findsOneWidget);
        expect(find.text('-122.084057'), findsOneWidget);
        expect(find.text('4.57 m/s'), findsOneWidget);
      },
    );
  });
}
