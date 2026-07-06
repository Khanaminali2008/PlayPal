import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/match_status.dart';
import '../providers/match_provider.dart';
import '../widgets/match_player_tile.dart';

/// Match detail screen.
///
/// Accepts a [Match] via GoRouter `extra` for instant rendering, then re-fetches
/// players reactively. Shows conditional Join / Leave / Cancel actions.
class MatchDetailScreen extends ConsumerWidget {
  final Match match;

  const MatchDetailScreen({
    super.key,
    required this.match,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final userId = ref.watch(authStateProvider).valueOrNull?.id ?? '';
    final controllerState = ref.watch(matchControllerProvider);
    final playersAsync = ref.watch(matchPlayersProvider(match.id));

    // Re-watch match detail so it updates after join/leave/cancel.
    final matchAsync = ref.watch(matchDetailProvider(match.id));
    final currentMatch = matchAsync.valueOrNull ?? match;

    final isOrganizer = currentMatch.createdBy == userId;

    // Check membership in the players list.
    final isMember = playersAsync.valueOrNull
            ?.any((p) => p.userId == userId) ??
        false;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Match Details',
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
            // ── Hero card ───────────────────────────────────────────────
            _HeroCard(match: currentMatch, theme: theme, cs: cs, isDark: isDark),
            const SizedBox(height: 16),

            // ── Details section ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionCard(
                    title: 'DETAILS',
                    isDark: isDark,
                    children: [
                      _InfoRow(
                        icon: Icons.sports_rounded,
                        label: currentMatch.sport,
                        sub: 'Sport',
                        cs: cs,
                        theme: theme,
                      ),
                      const SizedBox(height: 10),
                      _InfoRow(
                        icon: Icons.schedule_rounded,
                        label: _formatDateTime(currentMatch.scheduledAt),
                        sub: 'Scheduled',
                        cs: cs,
                        theme: theme,
                      ),
                      if (currentMatch.venueName != null) ...[
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.stadium_rounded,
                          label: currentMatch.venueName!,
                          sub: 'Venue',
                          cs: cs,
                          theme: theme,
                        ),
                      ],
                      if (currentMatch.locationNote != null) ...[
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.location_on_rounded,
                          label: currentMatch.locationNote!,
                          sub: 'Location note',
                          cs: cs,
                          theme: theme,
                        ),
                      ],
                      if (currentMatch.description != null &&
                          currentMatch.description!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _InfoRow(
                          icon: Icons.info_outline_rounded,
                          label: currentMatch.description!,
                          sub: 'Description',
                          cs: cs,
                          theme: theme,
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 16),

                  // ── Players section ──────────────────────────────────
                  Text(
                    'PLAYERS',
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

            // Player list
            playersAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Could not load players: $e',
                  style: TextStyle(color: cs.error),
                ),
              ),
              data: (players) {
                if (players.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Text(
                      'No players yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  );
                }
                return Column(
                  children: players
                      .map((p) => MatchPlayerTile(
                            player: p,
                            isCurrentUser: p.userId == userId,
                          ))
                      .toList(),
                );
              },
            ),

            const SizedBox(height: 120),
          ],
        ),
      ),

      // ── Bottom action bar ─────────────────────────────────────────────
      bottomNavigationBar: _ActionBar(
        match: currentMatch,
        isOrganizer: isOrganizer,
        isMember: isMember,
        isLoading: controllerState.isLoading,
        isDark: isDark,
        cs: cs,
        onJoin: () => _handleJoin(context, ref, userId),
        onLeave: () => _handleLeave(context, ref, userId),
        onCancel: () => _handleCancel(context, ref),
      ),
    );
  }

  // ── Action handlers ───────────────────────────────────────────────────────

  Future<void> _handleJoin(
      BuildContext context, WidgetRef ref, String userId) async {
    final success = await ref.read(matchControllerProvider.notifier).join(
          matchId: match.id,
          userId: userId,
        );
    if (!context.mounted) return;
    _showSnack(
      context,
      success != null ? 'You joined the match! 🎉' : _errorMessage(ref),
      success != null,
    );
  }

  Future<void> _handleLeave(
      BuildContext context, WidgetRef ref, String userId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave Match?'),
        content: const Text(
            'Are you sure you want to leave this match?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(ctx).colorScheme.error),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final success = await ref.read(matchControllerProvider.notifier).leave(
          matchId: match.id,
          userId: userId,
        );
    if (!context.mounted) return;
    _showSnack(
      context,
      success ? 'You left the match.' : _errorMessage(ref),
      success,
    );
    if (success) context.pop();
  }

  Future<void> _handleCancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Match?'),
        content: const Text(
            'This will cancel the match for all players. This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Match'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
                foregroundColor: Theme.of(ctx).colorScheme.error),
            child: const Text('Cancel Match'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final success = await ref
        .read(matchControllerProvider.notifier)
        .cancel(matchId: match.id);
    if (!context.mounted) return;
    _showSnack(
      context,
      success ? 'Match cancelled.' : _errorMessage(ref),
      success,
    );
    if (success) context.pop();
  }

  String _errorMessage(WidgetRef ref) {
    return ref.read(matchControllerProvider).error?.toString() ??
        'An error occurred.';
  }

  void _showSnack(BuildContext context, String message, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: success
            ? AppTheme.primaryTeal
            : Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _formatDateTime(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year} · $hour:$m $period';
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  final Match match;
  final ThemeData theme;
  final ColorScheme cs;
  final bool isDark;

  const _HeroCard({
    required this.match,
    required this.theme,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final (statusColor, statusBg) = _statusStyle(match.status);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: statusBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + status
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  match.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cs.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  match.status.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Player count progress
          Row(
            children: [
              Text(
                '${match.currentPlayerCount} / ${match.maxPlayers} players',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              if (match.availableSpots > 0)
                Text(
                  '(${match.availableSpots} spots left)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: match.maxPlayers > 0
                  ? match.currentPlayerCount / match.maxPlayers
                  : 0,
              backgroundColor: cs.onSurface.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _statusStyle(MatchStatus status) {
    switch (status) {
      case MatchStatus.open:
        return (
          const Color(0xFF0D9488),
          const Color(0xFF0D9488).withValues(alpha: 0.08),
        );
      case MatchStatus.full:
        return (
          const Color(0xFFF97316),
          const Color(0xFFF97316).withValues(alpha: 0.08),
        );
      case MatchStatus.cancelled:
        return (
          const Color(0xFFEF4444),
          const Color(0xFFEF4444).withValues(alpha: 0.08),
        );
      case MatchStatus.completed:
        return (
          const Color(0xFF6366F1),
          const Color(0xFF6366F1).withValues(alpha: 0.08),
        );
    }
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
  final Match match;
  final bool isOrganizer;
  final bool isMember;
  final bool isLoading;
  final bool isDark;
  final ColorScheme cs;
  final VoidCallback onJoin;
  final VoidCallback onLeave;
  final VoidCallback onCancel;

  const _ActionBar({
    required this.match,
    required this.isOrganizer,
    required this.isMember,
    required this.isLoading,
    required this.isDark,
    required this.cs,
    required this.onJoin,
    required this.onLeave,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    // Cancelled / completed — no actions.
    if (match.status == MatchStatus.cancelled ||
        match.status == MatchStatus.completed) {
      return const SizedBox.shrink();
    }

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
          // Organizer: cancel match
          if (isOrganizer) ...[
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isLoading ? null : onCancel,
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
                    : const Icon(Icons.cancel_outlined),
                label: const Text('Cancel Match'),
              ),
            ),
          ]
          // Non-organizer member: leave match
          else if (isMember) ...[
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
                label: const Text('Leave Match'),
              ),
            ),
          ]
          // Non-member: join (only when open)
          else if (match.status.isJoinable) ...[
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
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.group_add_rounded),
                label: const Text('Join Match'),
              ),
            ),
          ]
          // Full match, non-member
          else ...[
            Expanded(
              child: ElevatedButton(
                onPressed: null,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Match is Full'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
