import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../domain/entities/team.dart';

/// Reusable card displaying a [Team] summary.
///
/// Shows sport emoji, team name, member count, open/closed badge, and city.
class TeamCard extends StatelessWidget {
  final Team team;
  final VoidCallback onTap;

  const TeamCard({
    super.key,
    required this.team,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header: sport icon + name + open badge ─────────────
                Row(
                  children: [
                    _SportIcon(sport: team.sport),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            team.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            team.sport,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurface.withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _OpenBadge(isOpen: team.isOpen),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),

                // ── Footer: city + member count ────────────────────────
                Row(
                  children: [
                    if (team.city != null) ...[
                      Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: cs.onSurface.withValues(alpha: 0.45),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          team.city!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.6),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ] else
                      const Spacer(),
                    _MemberCountChip(
                      current: team.currentMemberCount,
                      max: team.maxMembers,
                      cs: cs,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ─────────────────────────────────────────────────────────────

class _SportIcon extends StatelessWidget {
  final String sport;
  const _SportIcon({required this.sport});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          _emoji(sport),
          style: const TextStyle(fontSize: 22),
        ),
      ),
    );
  }

  String _emoji(String sport) {
    final s = sport.toLowerCase();
    if (s.contains('cricket')) return '🏏';
    if (s.contains('football') || s.contains('soccer')) return '⚽';
    if (s.contains('basket')) return '🏀';
    if (s.contains('tennis')) return '🎾';
    if (s.contains('badminton')) return '🏸';
    if (s.contains('volley')) return '🏐';
    if (s.contains('hockey')) return '🏑';
    if (s.contains('swim')) return '🏊';
    if (s.contains('run') || s.contains('athlet')) return '🏃';
    return '🏅';
  }
}

class _OpenBadge extends StatelessWidget {
  final bool isOpen;
  const _OpenBadge({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final color = isOpen
        ? const Color(0xFF0D9488)
        : const Color(0xFF6366F1);
    final bg = color.withValues(alpha: 0.12);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isOpen ? 'Open' : 'Invite Only',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _MemberCountChip extends StatelessWidget {
  final int current;
  final int max;
  final ColorScheme cs;

  const _MemberCountChip({
    required this.current,
    required this.max,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    final isFull = current >= max;
    final color =
        isFull ? const Color(0xFFF97316) : cs.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.group_rounded, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            '$current / $max',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
