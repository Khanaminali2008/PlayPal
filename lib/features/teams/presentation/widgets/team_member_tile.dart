import 'package:flutter/material.dart';

import '../../../../app/theme.dart';
import '../../domain/entities/team_member.dart';
import '../../domain/entities/team_member_role.dart';

/// ListTile-style widget showing a member's avatar, display name, role badge,
/// and relative joined time.
class TeamMemberTile extends StatelessWidget {
  final TeamMember member;
  final bool isCurrentUser;

  const TeamMemberTile({
    super.key,
    required this.member,
    this.isCurrentUser = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final name = member.displayName ?? 'Unknown Player';
    final isCaptain = member.role == TeamMemberRole.captain;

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
          _Avatar(
            initials: member.initials,
            isCaptain: isCaptain,
            cs: cs,
          ),
          const SizedBox(width: 12),

          // Name + joined time
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCurrentUser ? '$name (You)' : name,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Joined ${_relativeTime(member.joinedAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),

          // Role badge
          _RoleBadge(role: member.role, cs: cs),
        ],
      ),
    );
  }

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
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
  final bool isCaptain;
  final ColorScheme cs;

  const _Avatar({
    required this.initials,
    required this.isCaptain,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isCaptain
        ? AppTheme.secondaryOrange.withValues(alpha: 0.15)
        : cs.primary.withValues(alpha: 0.12);
    final fg = isCaptain ? AppTheme.secondaryOrange : cs.primary;

    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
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
  final TeamMemberRole role;
  final ColorScheme cs;
  const _RoleBadge({required this.role, required this.cs});

  @override
  Widget build(BuildContext context) {
    final isCaptain = role == TeamMemberRole.captain;
    final color = isCaptain ? AppTheme.secondaryOrange : cs.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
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
