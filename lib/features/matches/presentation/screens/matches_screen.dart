import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/match_provider.dart';
import '../widgets/match_card.dart';

// ── Sport filter data ─────────────────────────────────────────────────────────

const _sportFilters = [
  ('🏆', 'All'),
  ('⚽', 'Football'),
  ('🏏', 'Cricket'),
  ('🏸', 'Badminton'),
  ('🏊', 'Swimming'),
  ('🏃', 'Running'),
  ('🏑', 'Hockey'),
  ('🎾', 'Tennis'),
  ('🏓', 'Table Tennis'),
];

/// Matches screen with Browse and My Matches tabs.
class MatchesScreen extends ConsumerStatefulWidget {
  const MatchesScreen({super.key});

  @override
  ConsumerState<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends ConsumerState<MatchesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int _selectedSport = 0;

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
    final userId = ref.watch(authStateProvider).valueOrNull?.id;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Matches',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            onPressed: _refreshAll,
          ),
        ],
        bottom: _buildTabBar(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push(AppRoutes.createMatch),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        child: const Icon(Icons.add_rounded),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _BrowseTab(
            userId: userId,
            selectedSport: _selectedSport,
            onSportChanged: (i) => setState(() => _selectedSport = i),
          ),
          _MyMatchesTab(userId: userId),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildTabBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(44),
      child: Container(
        color: Colors.white,
        child: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorWeight: 2,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
          tabs: const [Tab(text: 'Browse'), Tab(text: 'My Matches')],
        ),
      ),
    );
  }
}

// ── Browse Tab ────────────────────────────────────────────────────────────────

class _BrowseTab extends ConsumerWidget {
  final String? userId;
  final int selectedSport;
  final ValueChanged<int> onSportChanged;

  const _BrowseTab({
    required this.userId,
    required this.selectedSport,
    required this.onSportChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(openMatchesProvider);

    return Column(
      children: [
        // Sport filter chips
        Container(
          color: Colors.white,
          child: SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _sportFilters.length,
              itemBuilder: (_, i) {
                final (emoji, name) = _sportFilters[i];
                final isSelected = selectedSport == i;
                return GestureDetector(
                  onTap: () => onSportChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : const Color(0xFFE0E0E0),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 13)),
                        const SizedBox(width: 4),
                        Text(
                          name,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.white : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 4),

        // Match list
        Expanded(
          child: matchesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            error: (e, _) => _ErrorView(
              message: e.toString(),
              onRetry: () => ref.invalidate(openMatchesProvider),
            ),
            data: (matches) {
              if (matches.isEmpty) {
                return const EmptyStateWidget(
                  emoji: '⚽',
                  title: 'No matches available',
                  subtitle: 'Be the first to create one!',
                );
              }
              return RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async => ref.invalidate(openMatchesProvider),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: matches.length,
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: MatchCard(
                      match: matches[i],
                      onTap: () => context.push(
                        '${AppRoutes.matches}/${matches[i].id}',
                        extra: matches[i],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── My Matches Tab ────────────────────────────────────────────────────────────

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
      loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      error: (e, _) => _ErrorView(
        message: e.toString(),
        onRetry: () => ref.invalidate(userMatchesProvider(userId!)),
      ),
      data: (matches) {
        if (matches.isEmpty) {
          return const EmptyStateWidget(
            emoji: '🏟️',
            title: 'No matches yet',
            subtitle: 'Create or join a match to get started',
          );
        }
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async => ref.invalidate(userMatchesProvider(userId!)),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            itemCount: matches.length,
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MatchCard(
                match: matches[i],
                onTap: () => context.push(
                  '${AppRoutes.matches}/${matches[i].id}',
                  extra: matches[i],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ── Shared error view ─────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 52, color: AppColors.error),
            const SizedBox(height: 12),
            Text(message,
                style: GoogleFonts.inter(fontSize: 13, color: AppColors.error),
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
