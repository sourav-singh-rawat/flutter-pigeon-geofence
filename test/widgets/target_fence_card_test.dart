import 'package:flutter_test/flutter_test.dart';
import 'package:gps_geofence/src/location_api.g.dart';
import 'package:gps_geofence/widgets/target_fence_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget wrapWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('TargetFenceCard Tests', () {
    testWidgets('renders unpinned state and disables clear button', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          TargetFenceCard(
            targetPoint: null,
            radiusMeters: 50.0,
            onDropPin: () {},
            onClearPin: () {},
            canDropPin: true,
          ),
        ),
      );

      expect(find.textContaining('No pin dropped yet'), findsOneWidget);

      final clearButton = tester.widget<OutlinedButton>(
        find.widgetWithText(OutlinedButton, 'Clear Pin'),
      );
      expect(clearButton.onPressed, isNull);

      final dropButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Drop Pin Here'),
      );
      expect(dropButton.onPressed, isNotNull);
    });

    testWidgets('disables drop button when canDropPin is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapWidget(
          TargetFenceCard(
            targetPoint: null,
            radiusMeters: 50.0,
            onDropPin: () {},
            onClearPin: () {},
            canDropPin: false,
          ),
        ),
      );

      final dropButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Drop Pin Here'),
      );
      expect(dropButton.onPressed, isNull);
    });

    testWidgets('triggers callbacks on button clicks', (tester) async {
      bool dropped = false;
      bool cleared = false;

      final target = GpsPoint(
        latitude: 12.345678,
        longitude: 98.765432,
        speedMps: 0.0,
        timestampMs: 1700000000000,
      );

      await tester.pumpWidget(
        wrapWidget(
          TargetFenceCard(
            targetPoint: target,
            radiusMeters: 50.0,
            onDropPin: () => dropped = true,
            onClearPin: () => cleared = true,
            canDropPin: true,
          ),
        ),
      );

      expect(find.text('12.345678'), findsOneWidget);
      expect(find.text('98.765432'), findsOneWidget);
      expect(find.text('50 meters'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Drop Pin Here'));
      expect(dropped, isTrue);

      await tester.tap(find.widgetWithText(OutlinedButton, 'Clear Pin'));
      expect(cleared, isTrue);
    });
  });
}
