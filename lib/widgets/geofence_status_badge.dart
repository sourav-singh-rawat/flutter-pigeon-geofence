import 'package:material_ui/material_ui.dart';

class GeofenceStatusBadge extends StatelessWidget {
  const GeofenceStatusBadge({
    super.key,
    required this.hasFence,
    required this.distanceMeters,
    required this.radiusMeters,
  });

  final bool hasFence;
  final double? distanceMeters;
  final double radiusMeters;

  @override
  Widget build(BuildContext context) {
    if (!hasFence) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.location_off_outlined,
              size: 20,
              color: Colors.grey.shade700,
            ),
            const SizedBox(width: 8),
            Text(
              'NO ACTIVE GEOFENCE',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                letterSpacing: 0.8,
                color: Colors.grey.shade800,
              ),
            ),
          ],
        ),
      );
    }

    final isInside = distanceMeters != null && distanceMeters! <= radiusMeters;
    final color = isInside ? Colors.green.shade700 : Colors.orange.shade800;
    final bgColor = isInside ? Colors.green.shade50 : Colors.orange.shade50;
    final borderColor = isInside
        ? Colors.green.shade300
        : Colors.orange.shade300;
    final icon = isInside
        ? Icons.check_circle_outline
        : Icons.warning_amber_rounded;
    final label = isInside ? 'INSIDE ZONE' : 'OUTSIDE ZONE';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  letterSpacing: 1.1,
                  color: color,
                ),
              ),
            ],
          ),
          if (distanceMeters != null) ...[
            const SizedBox(height: 6),
            Text(
              'Distance to target: ${distanceMeters!.toStringAsFixed(1)} m (Radius: ${radiusMeters.toStringAsFixed(0)} m)',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: color.withValues(alpha: 0.9),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
