import 'package:flutter/material.dart';

import '../../domain/entities/venue_facility.dart';

/// A compact icon + label chip for a single [VenueFacility].
class FacilityChip extends StatelessWidget {
  final VenueFacility facility;

  const FacilityChip({super.key, required this.facility});

  /// Maps icon_name strings from the DB to Material icon data.
  IconData _resolveIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'parking':
        return Icons.local_parking_rounded;
      case 'shower':
      case 'changing_room':
      case 'locker':
        return Icons.shower_rounded;
      case 'wifi':
        return Icons.wifi_rounded;
      case 'cafe':
      case 'cafeteria':
      case 'canteen':
        return Icons.local_cafe_rounded;
      case 'first_aid':
      case 'medical':
        return Icons.medical_services_rounded;
      case 'ac':
      case 'air_conditioning':
        return Icons.ac_unit_rounded;
      case 'lighting':
      case 'floodlight':
        return Icons.light_rounded;
      case 'cctv':
      case 'security':
        return Icons.security_rounded;
      case 'washroom':
      case 'toilet':
        return Icons.wc_rounded;
      case 'equipment':
      case 'gear':
        return Icons.sports_rounded;
      case 'spectator':
      case 'seating':
        return Icons.event_seat_rounded;
      default:
        return Icons.check_circle_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.primary.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_resolveIcon(facility.iconName), size: 16, color: cs.primary),
          const SizedBox(width: 6),
          Text(
            facility.name,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
