import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../venues/domain/entities/venue.dart';
import '../providers/owner_dashboard_provider.dart';
import '../widgets/owner_venue_card.dart';
import '../widgets/stat_card.dart';
import 'owner_venue_detail_screen.dart';

/// Main owner dashboard screen.
///
/// Shows a stat strip (venue count, court count, booking counts) and a
/// list of the owner's venues. Tapping a venue opens [OwnerVenueDetailScreen].
class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final venuesAsync = ref.watch(ownerVenuesProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(ownerVenuesProvider),
          child: CustomScrollView(
            slivers: [
              // ── App bar ──────────────────────────────────────────
              SliverAppBar(
                backgroundColor: theme.scaffoldBackgroundColor,
                floating: true,
                title: Text(
                  'Owner Dashboard',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded),
                    tooltip: 'Refresh',
                    onPressed: () =>
                        ref.invalidate(ownerVenuesProvider),
                  ),
                ],
              ),

              // ── Greeting ─────────────────────────────────────────
              SliverToBoxAdapter(
                child: _Greeting(ref: ref, cs: cs, theme: theme),
              ),

              // ── Stats strip ──────────────────────────────────────
              SliverToBoxAdapter(
                child: venuesAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (venues) =>
                      _StatsStrip(venues: venues, ref: ref),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 8)),

              // ── Section title ────────────────────────────────────
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    'YOUR VENUES',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: cs.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ),

              // ── Venue list ───────────────────────────────────────
              venuesAsync.when(
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => SliverFillRemaining(
                  child: _ErrorView(
                    message: e.toString(),
                    onRetry: () =>
                        ref.invalidate(ownerVenuesProvider),
                  ),
                ),
                data: (venues) {
                  if (venues.isEmpty) {
                    return const SliverFillRemaining(
                      child: _EmptyVenueState(),
                    );
                  }
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => OwnerVenueCard(
                        venue: venues[i],
                        onTap: () => _openVenueDetail(
                            context, venues[i]),
                      ),
                      childCount: venues.length,
                    ),
                  );
                },
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),
            ],
          ),
        ),
      ),
    );
  }

  void _openVenueDetail(BuildContext context, Venue venue) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OwnerVenueDetailScreen(venue: venue),
      ),
    );
  }
}

// ── Greeting ──────────────────────────────────────────────────────────────────

class _Greeting extends StatelessWidget {
  final WidgetRef ref;
  final ColorScheme cs;
  final ThemeData theme;
  const _Greeting(
      {required this.ref, required this.cs, required this.theme});

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            greeting,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
          ),
          Text(
            user?.email.split('@').first ?? 'Owner',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Stats strip ───────────────────────────────────────────────────────────────

class _StatsStrip extends ConsumerWidget {
  final List<Venue> venues;
  const _StatsStrip({required this.venues, required WidgetRef ref});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Aggregate booking counts from all venue booking providers.
    int totalBookings = 0;
    int confirmedBookings = 0;
    for (final v in venues) {
      final bookings = ref.watch(venueBookingsProvider(v.id)).valueOrNull;
      if (bookings != null) {
        totalBookings += bookings.length;
        confirmedBookings +=
            bookings.where((b) => b.bookingStatus.name == 'confirmed').length;
      }
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          StatCard(
            icon: Icons.stadium_rounded,
            value: '${venues.length}',
            label: 'Venues',
            color: AppTheme.primaryTeal,
          ),
          const SizedBox(width: 12),
          StatCard(
            icon: Icons.calendar_today_rounded,
            value: '$totalBookings',
            label: 'Bookings',
            color: const Color(0xFF6366F1),
          ),
          const SizedBox(width: 12),
          StatCard(
            icon: Icons.check_circle_rounded,
            value: '$confirmedBookings',
            label: 'Confirmed',
            color: const Color(0xFF0D9488),
          ),
        ],
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _EmptyVenueState extends StatelessWidget {
  const _EmptyVenueState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.stadium_outlined,
            size: 64,
            color: cs.onSurface.withValues(alpha: 0.15),
          ),
          const SizedBox(height: 16),
          Text(
            'No venues yet',
            style: theme.textTheme.titleMedium?.copyWith(
                color: cs.onSurface.withValues(alpha: 0.45)),
          ),
          const SizedBox(height: 6),
          Text(
            'Add a venue in the Supabase console\nto get started.',
            style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurface.withValues(alpha: 0.3)),
            textAlign: TextAlign.center,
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
            Text(message,
                style: TextStyle(color: cs.error),
                textAlign: TextAlign.center),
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
