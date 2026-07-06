import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/match_status.dart';

/// Reusable card displaying a [Match] summary.
///
/// Used in both the Browse tab and the My Matches tab.
class MatchCard extends StatelessWidget {
  final Match match;
  final VoidCallback onTap;

  const MatchCard({
    super.key,
    required this.match,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final (statusColor, statusBg) = _statusColors(match.status, cs);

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
                // ── Header row: sport icon + title + status badge ──────────
                Row(
                  children: [
                    _SportIcon(sport: match.sport),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            match.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            match.sport,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurface.withValues(alpha: 0.55),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusBadge(
                      label: match.status.label,
                      color: statusColor,
                      bg: statusBg,
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),

                // ── Footer row: time + location + player count ─────────────
                Row(
                  children: [
                    // Scheduled time
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: cs.onSurface.withValues(alpha: 0.45),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDateTime(match.scheduledAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.6),
                      ),
                    ),

                    const Spacer(),

                    // Player count chip
                    _PlayerCountChip(
                      current: match.currentPlayerCount,
                      max: match.maxPlayers,
                      cs: cs,
                    ),
                  ],
                ),

                // Location note / venue name
                if (match.locationNote != null ||
                    match.venueName != null) ...[
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: cs.onSurface.withValues(alpha: 0.45),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          match.venueName ??
                              match.locationNote ??
                              '',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: cs.onSurface.withValues(alpha: 0.6),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  (Color, Color) _statusColors(MatchStatus status, ColorScheme cs) {
    switch (status) {
      case MatchStatus.open:
        return (const Color(0xFF0D9488), const Color(0xFF0D9488).withValues(alpha: 0.12));
      case MatchStatus.full:
        return (const Color(0xFFF97316), const Color(0xFFF97316).withValues(alpha: 0.12));
      case MatchStatus.cancelled:
        return (const Color(0xFFEF4444), const Color(0xFFEF4444).withValues(alpha: 0.12));
      case MatchStatus.completed:
        return (const Color(0xFF6366F1), const Color(0xFF6366F1).withValues(alpha: 0.12));
    }
  }

  String _formatDateTime(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '${months[dt.month - 1]} ${dt.day} · $hour:$m $period';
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

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bg;

  const _StatusBadge({
    required this.label,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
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

class _PlayerCountChip extends StatelessWidget {
  final int current;
  final int max;
  final ColorScheme cs;

  const _PlayerCountChip({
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
