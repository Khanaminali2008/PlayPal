import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/team.dart';
import '../providers/team_provider.dart';
import '../widgets/team_card.dart';

/// Main teams screen with two tabs:
///   • Browse — all teams
///   • My Teams — teams the current user created or joined
class TeamsScreen extends ConsumerStatefulWidget {
  const TeamsScreen({super.key});

  @override
  ConsumerState<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends ConsumerState<TeamsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _refreshAll() {
    ref.invalidate(allTeamsProvider);
    final userId = ref.read(authStateProvider).valueOrNull?.id;
    if (userId != null) ref.invalidate(userTeamsProvider(userId));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final userId = ref.watch(authStateProvider).valueOrNull?.id;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Teams',
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _refreshAll,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: cs.primary,
          unselectedLabelColor: cs.onSurface.withValues(alpha: 0.5),
          indicatorColor: cs.primary,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: 'Browse'),
            Tab(text: 'My Teams'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createTeam),
        backgroundColor: cs.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.group_add_rounded),
        label: const Text('Create Team'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _BrowseTab(userId: userId),
          _MyTeamsTab(userId: userId),
        ],
      ),
    );
  }
}

// ── Browse Tab ───────────────────────────────────────────────────────────────

class _BrowseTab extends ConsumerWidget {
  final String? userId;
  const _BrowseTab({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teamsAsync = ref.watch(allTeamsProvider);

    return teamsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _ErrorView(
        message: e.toString(),
        onRetry: () => ref.invalidate(allTeamsProvider),
      ),
      data: (teams) {
        if (teams.isEmpty) {
          return const _EmptyState(
            icon: Icons.groups_rounded,
            message: 'No teams yet',
            subtitle: 'Be the first to create one!',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(allTeamsProvider),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 100),
            itemCount: teams.length,
            itemBuilder: (ctx, i) => TeamCard(
              team: teams[i],
              onTap: () => _openDetail(ctx, teams[i]),
            ),
          ),
        );
      },
    );
  }

  void _openDetail(BuildContext context, Team team) {
    context.push('${AppRoutes.teams}/${team.id}', extra: team);
  }
}

// ── My Teams Tab ─────────────────────────────────────────────────────────────

class _MyTeamsTab extends ConsumerWidget {
  final String? userId;
  const _MyTeamsTab({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId == null) {
      return const Center(child: Text('Not logged in.'));
    }

    final teamsAsync = ref.watch(userTeamsProvider(userId!));

    return teamsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _ErrorView(
        message: e.toString(),
        onRetry: () => ref.invalidate(userTeamsProvider(userId!)),
      ),
      data: (teams) {
        if (teams.isEmpty) {
          return const _EmptyState(
            icon: Icons.emoji_people_rounded,
            message: 'No teams yet',
            subtitle: 'Create or join a team to get started',
          );
        }
        return RefreshIndicator(
          onRefresh: () async =>
              ref.invalidate(userTeamsProvider(userId!)),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 100),
            itemCount: teams.length,
            itemBuilder: (ctx, i) => TeamCard(
              team: teams[i],
              onTap: () => _openDetail(ctx, teams[i]),
            ),
          ),
        );
      },
    );
  }

  void _openDetail(BuildContext context, Team team) {
    context.push('${AppRoutes.teams}/${team.id}', extra: team);
  }
}

// ── Shared helper widgets ────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  final String subtitle;
  const _EmptyState({
    required this.icon,
    required this.message,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: cs.onSurface.withValues(alpha: 0.15)),
          const SizedBox(height: 16),
          Text(
            message,
            style: theme.textTheme.titleMedium
                ?.copyWith(color: cs.onSurface.withValues(alpha: 0.5)),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: cs.onSurface.withValues(alpha: 0.3)),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 52, color: cs.error),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(color: cs.error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
