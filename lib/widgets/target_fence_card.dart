import 'package:material_ui/material_ui.dart';

import '../src/location_api.g.dart';

class TargetFenceCard extends StatelessWidget {
  const TargetFenceCard({
    super.key,
    required this.targetPoint,
    required this.radiusMeters,
    required this.onDropPin,
    required this.onClearPin,
    required this.canDropPin,
  });

  final GpsPoint? targetPoint;
  final double radiusMeters;
  final VoidCallback onDropPin;
  final VoidCallback onClearPin;
  final bool canDropPin;

  @override
  Widget build(BuildContext context) {
    final hasFence = targetPoint != null;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.fmd_good,
                  color: hasFence ? Colors.red.shade600 : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  'Geofence Target (Pigeon)',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            if (hasFence) ...[
              _buildInfoRow(
                'Pinned Lat',
                targetPoint!.latitude.toStringAsFixed(6),
              ),
              const SizedBox(height: 6),
              _buildInfoRow(
                'Pinned Lng',
                targetPoint!.longitude.toStringAsFixed(6),
              ),
              const SizedBox(height: 6),
              _buildInfoRow(
                'Target Radius',
                '${radiusMeters.toStringAsFixed(0)} meters',
              ),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  'No pin dropped yet. Tap "Drop Pin Here" to create a NativeGeofence instance at current location.',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13.5),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: canDropPin ? onDropPin : null,
                    icon: const Icon(Icons.pin_drop),
                    label: const Text('Drop Pin Here'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: hasFence ? onClearPin : null,
                    icon: const Icon(Icons.clear),
                    label: const Text('Clear Pin'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      side: BorderSide(
                        color: hasFence
                            ? Colors.red.shade300
                            : Colors.grey.shade300,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13.5, color: Colors.grey.shade700),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}
