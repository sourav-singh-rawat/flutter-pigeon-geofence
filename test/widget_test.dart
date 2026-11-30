import 'package:flutter_test/flutter_test.dart';
import 'package:gps_geofence/main.dart';

void main() {
  testWidgets('Dashboard initial smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Verify app bar title
    expect(find.text('GPS Geofence Dashboard'), findsOneWidget);

    // Verify initial badge and card states
    expect(find.text('NO ACTIVE GEOFENCE'), findsOneWidget);
    expect(find.text('Drop Pin Here'), findsOneWidget);
    expect(find.text('Clear Pin'), findsOneWidget);
  });
}
