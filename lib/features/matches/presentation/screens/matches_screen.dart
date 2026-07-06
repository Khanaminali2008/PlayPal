import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/match.dart';
import '../providers/match_provider.dart';
import '../widgets/match_card.dart';

/// Main matches screen with two tabs:
///   • Browse — all open/full matches
///   • My Matches — matches the current user created or joined
class MatchesScreen extends ConsumerStatefulWidget {
  const MatchesScreen({super.key});

  @override
  ConsumerState<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends ConsumerState<MatchesScreen>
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
    ref.invalidate(openMatchesProvider);
    final userId = ref.read(authStateProvider).valueOrNull?.id;
    if (userId != null) ref.invalidate(userMatchesProvider(userId));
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
          'Matches',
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
            Tab(text: 'My Matches'),
          ],
        ),
      ),

      // FAB — create a new match
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createMatch),
        backgroundColor: cs.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Create Match'),
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          // ── Browse tab ─────────────────────────────────────────────────
          _BrowseTab(userId: userId),

          // ── My Matches tab ─────────────────────────────────────────────
          _MyMatchesTab(userId: userId),
        ],
      ),
    );
  }
}

// ── Browse Tab ──────────────────────────────────────────────────────────────

class _BrowseTab extends ConsumerWidget {
  final String? userId;
  const _BrowseTab({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(openMatchesProvider);

    return matchesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _ErrorView(
        message: e.toString(),
        onRetry: () => ref.invalidate(openMatchesProvider),
      ),
      data: (matches) {
        if (matches.isEmpty) {
          return const _EmptyState(
            icon: Icons.sports_rounded,
            message: 'No matches available',
            subtitle: 'Be the first to create one!',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(openMatchesProvider),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 100),
            itemCount: matches.length,
            itemBuilder: (context, i) {
              final match = matches[i];
              return MatchCard(
                match: match,
                onTap: () => _openDetail(context, match),
              );
            },
          ),
        );
      },
    );
  }

  void _openDetail(BuildContext context, Match match) {
    context.push(
      '${AppRoutes.matches}/${match.id}',
      extra: match,
    );
  }
}

// ── My Matches Tab ──────────────────────────────────────────────────────────

class _MyMatchesTab extends ConsumerWidget {
  final String? userId;
  const _MyMatchesTab({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (userId == null) {
      return const Center(child: Text('Not logged in.'));
    }

    final matchesAsync = ref.watch(userMatchesProvider(userId!));

    return matchesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _ErrorView(
        message: e.toString(),
        onRetry: () => ref.invalidate(userMatchesProvider(userId!)),
      ),
      data: (matches) {
        if (matches.isEmpty) {
          return const _EmptyState(
            icon: Icons.event_available_rounded,
            message: 'No matches yet',
            subtitle: 'Create or join a match to get started',
          );
        }
        return RefreshIndicator(
          onRefresh: () async =>
              ref.invalidate(userMatchesProvider(userId!)),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 100),
            itemCount: matches.length,
            itemBuilder: (context, i) {
              final match = matches[i];
              return MatchCard(
                match: match,
                onTap: () => _openDetail(context, match),
              );
            },
          ),
        );
      },
    );
  }

  void _openDetail(BuildContext context, Match match) {
    context.push(
      '${AppRoutes.matches}/${match.id}',
      extra: match,
    );
  }
}

// ── Shared sub-widgets ───────────────────────────────────────────────────────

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
            style: theme.textTheme.titleMedium?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.3),
            ),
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
