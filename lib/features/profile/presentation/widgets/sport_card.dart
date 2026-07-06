import 'package:flutter/material.dart';

import '../../domain/entities/user_sport.dart';
import 'skill_level_badge.dart';

/// Card displaying a sport's name, skill level badge, and an edit icon.
class SportCard extends StatelessWidget {
  final UserSport sport;
  final VoidCallback onEdit;

  const SportCard({
    super.key,
    required this.sport,
    required this.onEdit,
  });

  /// Returns a sport-appropriate icon.
  IconData _sportIcon(String name) {
    final lower = name.toLowerCase();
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
    } else if (lower.contains('golf')) {
      return Icons.golf_course_rounded;
    } else {
      return Icons.sports_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            // Sport icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: cs.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _sportIcon(sport.sportName),
                color: cs.primary,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),

            // Sport info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sport.sportName,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  SkillLevelBadge(level: sport.skillLevel),
                ],
              ),
            ),

            // Edit button
            IconButton(
              icon: Icon(Icons.edit_rounded, color: cs.primary, size: 20),
              onPressed: onEdit,
              tooltip: 'Edit sport',
            ),
          ],
        ),
      ),
    );
  }
}
