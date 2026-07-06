import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../domain/entities/slot.dart';
import '../../domain/entities/slot_status.dart';

/// Displays a single time slot tile — tappable only if the slot is available.
class SlotTile extends StatelessWidget {
  final Slot slot;
  final bool isSelected;
  final VoidCallback? onTap;

  const SlotTile({
    super.key,
    required this.slot,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final available = slot.status == SlotStatus.available;

    final borderColor = isSelected
        ? cs.primary
        : available
            ? (isDark ? AppTheme.borderDark : AppTheme.borderLight)
            : cs.error.withValues(alpha: 0.3);

    final bgColor = isSelected
        ? cs.primary.withValues(alpha: 0.12)
        : available
            ? (isDark ? AppTheme.darkSurface : Colors.white)
            : cs.error.withValues(alpha: 0.05);

    return GestureDetector(
      onTap: available ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: isSelected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            // Time column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatTime(slot.startDatetime),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: available
                          ? cs.onSurface
                          : cs.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_formatTime(slot.startDatetime)} – ${_formatTime(slot.endDatetime)}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                ],
              ),
            ),

            // Duration badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: available
                    ? cs.primary.withValues(alpha: 0.1)
                    : cs.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                _durationLabel(slot.duration),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: available ? cs.primary : cs.error,
                ),
              ),
            ),

            const SizedBox(width: 10),

            // Status or selection indicator
            if (isSelected)
              Icon(Icons.check_circle_rounded,
                  color: cs.primary, size: 20)
            else if (!available)
              Icon(Icons.lock_outline_rounded,
                  color: cs.error.withValues(alpha: 0.7), size: 18)
            else
              Icon(Icons.radio_button_unchecked_rounded,
                  color: cs.onSurface.withValues(alpha: 0.3), size: 20),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$hour:$m $period';
  }

  String _durationLabel(Duration d) {
    final totalMinutes = d.inMinutes;
    if (totalMinutes < 60) return '${totalMinutes}m';
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }
}
