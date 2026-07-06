import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../domain/entities/match_player.dart';
import '../../domain/entities/match_player_role.dart';

/// ListTile-style widget showing a player's avatar, name, role badge,
/// and join time.
///
/// Only active players are normally passed to this widget; left/kicked rows
/// are filtered in the datasource.
class MatchPlayerTile extends StatelessWidget {
  final MatchPlayer player;
  final bool isCurrentUser;

  const MatchPlayerTile({
    super.key,
    required this.player,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final name = player.displayName ?? 'Unknown Player';
    final isOrganizer = player.role == MatchPlayerRole.organizer;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentUser
              ? cs.primary.withValues(alpha: 0.4)
              : (isDark ? AppTheme.borderDark : AppTheme.borderLight),
          width: isCurrentUser ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        children: [
          // Avatar
          _Avatar(initials: player.initials, isOrganizer: isOrganizer, cs: cs),
          const SizedBox(width: 12),

          // Name + join time
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        isCurrentUser ? '$name (You)' : name,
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
                const SizedBox(height: 2),
                Text(
                  'Joined ${_formatJoinedAt(player.joinedAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),

          // Role badge
          _RoleBadge(role: player.role, cs: cs),
        ],
      ),
    );
  }

  String _formatJoinedAt(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 30) return '${diff.inDays}d ago';
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[dt.month - 1]} ${dt.day}';
  }
}

// ── Sub-widgets ─────────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  final String initials;
  final bool isOrganizer;
  final ColorScheme cs;

  const _Avatar({
    required this.initials,
    required this.isOrganizer,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isOrganizer
        ? AppTheme.secondaryOrange.withValues(alpha: 0.15)
        : cs.primary.withValues(alpha: 0.12);
    final fg = isOrganizer ? AppTheme.secondaryOrange : cs.primary;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: fg,
          ),
        ),
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  final MatchPlayerRole role;
  final ColorScheme cs;

  const _RoleBadge({required this.role, required this.cs});

  @override
  Widget build(BuildContext context) {
    final isOrganizer = role == MatchPlayerRole.organizer;
    final color = isOrganizer ? AppTheme.secondaryOrange : cs.primary;
    final bg = color.withValues(alpha: 0.12);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        role.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
