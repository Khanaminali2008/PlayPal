import 'package:flutter/material.dart';

import '../../../venues/domain/entities/court.dart';

/// Row tile for a single [Court] shown under a venue's court list.
///
/// Shows sport type, name, price, court type, and an availability toggle.
class OwnerCourtTile extends StatelessWidget {
  final Court court;
  final bool isToggling;

  /// Called when the owner taps the availability switch.
  final ValueChanged<bool> onToggle;

  const OwnerCourtTile({
    super.key,
    required this.court,
    required this.onToggle,
    this.isToggling = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          // Sport emoji + name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(_sportEmoji(court.sportType),
                        style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        court.name,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: cs.onSurface,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${court.courtType.label} · ₹${court.pricePerHour.toStringAsFixed(0)}/hr',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),

          // Availability toggle
          if (isToggling)
            const SizedBox(
              width: 24,
              height: 24,
              child:
                  CircularProgressIndicator(strokeWidth: 2),
            )
          else
            Switch(
              value: court.isAvailable,
              onChanged: onToggle,
              activeThumbColor: cs.primary,
            ),
        ],
      ),
    );
  }

  String _sportEmoji(String sport) {
    final s = sport.toLowerCase();
    if (s.contains('cricket')) return '🏏';
    if (s.contains('football') || s.contains('soccer')) return '⚽';
    if (s.contains('basket')) return '🏀';
    if (s.contains('tennis')) return '🎾';
    if (s.contains('badminton')) return '🏸';
    if (s.contains('volley')) return '🏐';
    if (s.contains('hockey')) return '🏑';
    if (s.contains('swim')) return '🏊';
    return '🏅';
  }
}
