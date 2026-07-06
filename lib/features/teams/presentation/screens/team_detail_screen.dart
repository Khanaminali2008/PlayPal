import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/team.dart';
import '../providers/team_provider.dart';
import '../widgets/team_member_tile.dart';

/// Team detail screen.
///
/// Accepts a [Team] via GoRouter `extra` for instant rendering,
/// then re-fetches members reactively. Shows conditional
/// Join / Leave actions.
class TeamDetailScreen extends ConsumerWidget {
  final Team team;
  const TeamDetailScreen({super.key, required this.team});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final userId = ref.watch(authStateProvider).valueOrNull?.id ?? '';
    final controllerState = ref.watch(teamControllerProvider);

    // Re-watch live — refreshed after join/leave.
    final teamAsync = ref.watch(teamDetailProvider(team.id));
    final currentTeam = teamAsync.valueOrNull ?? team;

    final membersAsync = ref.watch(teamMembersProvider(team.id));

    final isCaptain = currentTeam.createdBy == userId;
    final isMember = membersAsync.valueOrNull
            ?.any((m) => m.userId == userId) ??
        false;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Team Details',
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero card ────────────────────────────────────────────
            _HeroCard(
                team: currentTeam,
                theme: theme,
                cs: cs,
                isDark: isDark),
            const SizedBox(height: 16),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Details section ────────────────────────────────
                  _SectionCard(
                    title: 'DETAILS',
                    isDark: isDark,
                    children: [
                      _InfoRow(
                        icon: Icons.sports_rounded,
                        sub: 'Sport',
                        label: currentTeam.sport,
                        cs: cs,
                        theme: theme,
                      ),
                      if (currentTeam.city != null) ...[
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.location_on_rounded,
                          sub: 'City',
                          label: currentTeam.city!,
                          cs: cs,
                          theme: theme,
                        ),
                      ],
                      const SizedBox(height: 10),
                      _InfoRow(
                        icon: currentTeam.isOpen
                            ? Icons.lock_open_rounded
                            : Icons.lock_rounded,
                        sub: 'Membership',
                        label: currentTeam.isOpen ? 'Open to all' : 'Invite only',
                        cs: cs,
                        theme: theme,
                      ),
                      if (currentTeam.description != null &&
                          currentTeam.description!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.info_outline_rounded,
                          sub: 'Description',
                          label: currentTeam.description!,
                          cs: cs,
                          theme: theme,
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── Members heading ────────────────────────────────
                  Text(
                    'MEMBERS',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface.withValues(alpha: 0.4),
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            // ── Member list ──────────────────────────────────────────
            membersAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Could not load members: $e',
                  style: TextStyle(color: cs.error),
                ),
              ),
              data: (members) {
                if (members.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Text(
                      'No members yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  );
                }
                return Column(
                  children: members
                      .map((m) => TeamMemberTile(
                            member: m,
                            isCurrentUser: m.userId == userId,
                          ))
                      .toList(),
                );
              },
            ),

            const SizedBox(height: 120),
          ],
        ),
      ),

      // ── Bottom action bar ────────────────────────────────────────────
      bottomNavigationBar: _ActionBar(
        team: currentTeam,
        isCaptain: isCaptain,
        isMember: isMember,
        isLoading: controllerState.isLoading,
        isDark: isDark,
        cs: cs,
        onJoin: () => _handleJoin(context, ref, userId),
        onLeave: () => _handleLeave(context, ref, userId),
      ),
    );
  }

  // ── Handlers ─────────────────────────────────────────────────────────────

  Future<void> _handleJoin(
      BuildContext context, WidgetRef ref, String userId) async {
    final result = await ref.read(teamControllerProvider.notifier).join(
          teamId: team.id,
          userId: userId,
        );
    if (!context.mounted) return;
    _showSnack(
      context,
      result != null ? 'You joined the team! 🎉' : _errorMsg(ref),
      result != null,
    );
  }

  Future<void> _handleLeave(
      BuildContext context, WidgetRef ref, String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave Team?'),
        content:
            const Text('Are you sure you want to leave this team?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
                foregroundColor:
                    Theme.of(ctx).colorScheme.error),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final success = await ref
        .read(teamControllerProvider.notifier)
        .leave(teamId: team.id, userId: userId);
    if (!context.mounted) return;

    _showSnack(
      context,
      success ? 'You left the team.' : _errorMsg(ref),
      success,
    );
    if (success) context.pop();
  }

  String _errorMsg(WidgetRef ref) =>
      ref.read(teamControllerProvider).error?.toString() ??
      'An error occurred.';

  void _showSnack(BuildContext context, String msg, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: success
            ? AppTheme.primaryTeal
            : Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  final Team team;
  final ThemeData theme;
  final ColorScheme cs;
  final bool isDark;
  const _HeroCard({
    required this.team,
    required this.theme,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final openColor = team.isOpen
        ? const Color(0xFF0D9488)
        : const Color(0xFF6366F1);
    final bg = openColor.withValues(alpha: 0.08);
    final border = openColor.withValues(alpha: 0.25);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name + open badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  team.name,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: openColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  team.isOpen ? 'Open' : 'Invite Only',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: openColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Member count progress
          Row(
            children: [
              Text(
                '${team.currentMemberCount} / ${team.maxMembers} members',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              if (team.availableSpots > 0)
                Text(
                  '(${team.availableSpots} spots left)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: openColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: team.maxMembers > 0
                  ? team.currentMemberCount / team.maxMembers
                  : 0,
              backgroundColor: cs.onSurface.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(openColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool isDark;
  const _SectionCard({
    required this.title,
    required this.children,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
          Text(
            title,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onSurface.withValues(alpha: 0.4),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? sub;
  final ColorScheme cs;
  final ThemeData theme;
  const _InfoRow({
    required this.icon,
    required this.label,
    this.sub,
    required this.cs,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: cs.primary, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sub != null)
                Text(
                  sub!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.45),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: cs.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionBar extends StatelessWidget {
  final Team team;
  final bool isCaptain;
  final bool isMember;
  final bool isLoading;
  final bool isDark;
  final ColorScheme cs;
  final VoidCallback onJoin;
  final VoidCallback onLeave;

  const _ActionBar({
    required this.team,
    required this.isCaptain,
    required this.isMember,
    required this.isLoading,
    required this.isDark,
    required this.cs,
    required this.onJoin,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
          ),
        ),
      ),
      child: Row(
        children: [
          // Captain — no self-join/leave action (they manage the team)
          if (isCaptain)
            Expanded(
              child: ElevatedButton.icon(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.star_rounded),
                label: const Text('You are the Captain'),
              ),
            )
          // Non-captain member — leave
          else if (isMember)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isLoading ? null : onLeave,
                style: OutlinedButton.styleFrom(
                  foregroundColor: cs.error,
                  side: BorderSide(color: cs.error),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: isLoading
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: cs.error),
                      )
                    : const Icon(Icons.exit_to_app_rounded),
                label: const Text('Leave Team'),
              ),
            )
          // Non-member, open team — join
          else if (team.isOpen && team.hasAvailableSpot)
            Expanded(
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : onJoin,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white),
                      )
                    : const Icon(Icons.group_add_rounded),
                label: const Text('Join Team'),
              ),
            )
          // Full or invite-only — disabled
          else
            Expanded(
              child: ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  team.hasAvailableSpot ? 'Invite Only' : 'Team is Full',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
