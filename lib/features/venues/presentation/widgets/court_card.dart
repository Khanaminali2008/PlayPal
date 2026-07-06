import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../app/theme.dart';
import '../../domain/entities/court.dart';
import '../../domain/entities/court_type.dart';

/// Card displaying a single [Court]'s name, sport, type badge, price, and
/// availability.
class CourtCard extends StatelessWidget {
  final Court court;

  const CourtCard({super.key, required this.court});

  Color _courtTypeColor(CourtType type) {
    switch (type) {
      case CourtType.indoor:
        return const Color(0xFF6366F1); // indigo
      case CourtType.outdoor:
        return const Color(0xFF16A34A); // green
      case CourtType.rooftop:
        return AppTheme.secondaryOrange;
    }
  }

  IconData _sportIcon(String sport) {
    final lower = sport.toLowerCase();
    if (lower.contains('football') || lower.contains('soccer')) {
      return Icons.sports_soccer_rounded;
    } else if (lower.contains('basket')) {
      return Icons.sports_basketball_rounded;
    } else if (lower.contains('cricket')) {
      return Icons.sports_cricket_rounded;
    } else if (lower.contains('tennis')) {
      return Icons.sports_tennis_rounded;
    } else if (lower.contains('badminton')) {
      return Icons.sports_tennis_rounded;
    } else if (lower.contains('swim')) {
      return Icons.pool_rounded;
    } else if (lower.contains('volley')) {
      return Icons.sports_volleyball_rounded;
    } else {
      return Icons.sports_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final typeColor = _courtTypeColor(court.courtType);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Sport icon circle
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cs.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_sportIcon(court.sportType),
                    color: cs.primary, size: 22),
              ),
              const SizedBox(width: 14),

              // Court info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      court.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          court.sportType,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurface.withOpacity(0.55),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Court type badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: typeColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            court.courtType.label,
                            style: TextStyle(
                              color: typeColor,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Price + availability
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₹${court.pricePerHour.toStringAsFixed(0)}/hr',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.primary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: court.isAvailable
                              ? const Color(0xFF22C55E)
                              : const Color(0xFFEF4444),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        court.isAvailable ? 'Available' : 'Booked',
                        style: TextStyle(
                          fontSize: 11,
                          color: court.isAvailable
                              ? const Color(0xFF22C55E)
                              : const Color(0xFFEF4444),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          // Book button
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => context.push(
                AppRoutes.slots,
                extra: {
                  'courtId': court.id,
                  'courtName': court.name,
                  'sport': court.sportType,
                  'hourlyPrice': court.pricePerHour,
                },
              ),
              style: TextButton.styleFrom(
                foregroundColor: cs.primary,
                backgroundColor: cs.primary.withOpacity(0.08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              icon: const Icon(Icons.calendar_month_rounded, size: 18),
              label: const Text(
                'View Slots',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
