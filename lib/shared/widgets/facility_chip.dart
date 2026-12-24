import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Small rounded chip showing a venue facility.
///
/// Shows an icon on the left and a text label on the right.
/// Uses a light grey background (#F5F5F5) with dark grey text.
///
/// Example usage:
/// ```dart
/// FacilityChip(icon: Icons.bolt_rounded, label: 'Floodlights')
/// FacilityChip(icon: Icons.local_parking_rounded, label: 'Parking')
/// FacilityChip(icon: Icons.shower_rounded, label: 'Changing Room')
/// ```
class FacilityChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? iconColor;

  const FacilityChip({
    super.key,
    required this.icon,
    required this.label,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = iconColor ?? AppColors.textSecondary;
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceSecondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
