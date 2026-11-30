import 'package:material_ui/material_ui.dart';

import '../src/location_api.g.dart';

class CoordinatesCard extends StatelessWidget {
  const CoordinatesCard({super.key, required this.point});

  final GpsPoint? point;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: point == null
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.0),
                  child: Column(
                    children: [
                      CircularProgressIndicator.adaptive(),
                      SizedBox(height: 12),
                      Text('Waiting for GPS coordinates...'),
                    ],
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.my_location,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Live GPS Telemetry',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _buildDataRow(
                    context,
                    label: 'Latitude',
                    value: point!.latitude.toStringAsFixed(6),
                    icon: Icons.explore_outlined,
                  ),
                  const SizedBox(height: 8),
                  _buildDataRow(
                    context,
                    label: 'Longitude',
                    value: point!.longitude.toStringAsFixed(6),
                    icon: Icons.explore_outlined,
                  ),
                  const SizedBox(height: 8),
                  _buildDataRow(
                    context,
                    label: 'Speed',
                    value: '${point!.speedMps.toStringAsFixed(2)} m/s',
                    icon: Icons.speed,
                    valueColor: Colors.blue.shade700,
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildDataRow(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
            color: valueColor ?? Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }
}
