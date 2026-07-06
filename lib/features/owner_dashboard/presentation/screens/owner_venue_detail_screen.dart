import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../../venues/domain/entities/venue.dart';
import '../../../venues/presentation/providers/venue_provider.dart';
import '../providers/owner_dashboard_provider.dart';
import '../widgets/owner_booking_tile.dart';
import '../widgets/owner_court_tile.dart';

/// Owner-facing venue detail screen.
///
/// Three tabs:
///   • Overview  — venue info + active/inactive toggle
///   • Courts    — list with availability switches
///   • Bookings  — recent bookings for this venue
class OwnerVenueDetailScreen extends ConsumerStatefulWidget {
  final Venue venue;
  const OwnerVenueDetailScreen({super.key, required this.venue});

  @override
  ConsumerState<OwnerVenueDetailScreen> createState() =>
      _OwnerVenueDetailScreenState();
}

class _OwnerVenueDetailScreenState
    extends ConsumerState<OwnerVenueDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  // Track which courts are currently being toggled.
  final Set<String> _togglingCourts = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    // Use the existing venueCourtsProvider from venue_provider.dart.
    final courtsAsync = ref.watch(venueCourtsProvider(widget.venue.id));
    final bookingsAsync =
        ref.watch(venueBookingsProvider(widget.venue.id));
    final controllerState = ref.watch(ownerControllerProvider);

    // Optimistically show the latest venue state from the owner list.
    final venueAsync = ref.watch(ownerVenuesProvider);
    final currentVenue = venueAsync.valueOrNull?.firstWhere(
          (v) => v.id == widget.venue.id,
          orElse: () => widget.venue,
        ) ??
        widget.venue;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          currentVenue.name,
          style: theme.textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: cs.primary,
          unselectedLabelColor: cs.onSurface.withValues(alpha: 0.5),
          indicatorColor: cs.primary,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Courts'),
            Tab(text: 'Bookings'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ── Overview ─────────────────────────────────────────────
          _OverviewTab(
            venue: currentVenue,
            isLoading: controllerState.isLoading,
            onToggleStatus: () => _toggleVenueStatus(currentVenue),
          ),

          // ── Courts ───────────────────────────────────────────────
          courtsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _ErrorView(
              message: e.toString(),
              onRetry: () =>
                  ref.invalidate(venueCourtsProvider(widget.venue.id)),
            ),
            data: (courts) {
              if (courts.isEmpty) {
                return const _EmptyState(
                  icon: Icons.sports_outlined,
                  message: 'No courts yet',
                );
              }
              return RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(venueCourtsProvider(widget.venue.id)),
                child: ListView.builder(
                  padding:
                      const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: courts.length,
                  itemBuilder: (ctx, i) {
                    final court = courts[i];
                    return OwnerCourtTile(
                      court: court,
                      isToggling: _togglingCourts.contains(court.id),
                      onToggle: (val) => _toggleCourt(
                          court.id, val, widget.venue.id),
                    );
                  },
                ),
              );
            },
          ),

          // ── Bookings ─────────────────────────────────────────────
          bookingsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _ErrorView(
              message: e.toString(),
              onRetry: () =>
                  ref.invalidate(venueBookingsProvider(widget.venue.id)),
            ),
            data: (bookings) {
              if (bookings.isEmpty) {
                return const _EmptyState(
                  icon: Icons.calendar_today_rounded,
                  message: 'No bookings yet',
                );
              }
              return RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(venueBookingsProvider(widget.venue.id)),
                child: ListView.builder(
                  padding:
                      const EdgeInsets.only(top: 8, bottom: 24),
                  itemCount: bookings.length,
                  itemBuilder: (ctx, i) =>
                      OwnerBookingTile(booking: bookings[i]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ── Handlers ─────────────────────────────────────────────────────────────

  Future<void> _toggleCourt(
      String courtId, bool val, String venueId) async {
    setState(() => _togglingCourts.add(courtId));
    try {
      await ref.read(ownerControllerProvider.notifier).toggleCourt(
            courtId: courtId,
            isAvailable: val,
            venueId: venueId,
          );
      // Refresh the courts list.
      ref.invalidate(venueCourtsProvider(venueId));
    } finally {
      if (mounted) setState(() => _togglingCourts.remove(courtId));
    }
  }

  Future<void> _toggleVenueStatus(Venue current) async {
    await ref.read(ownerControllerProvider.notifier).setVenueStatus(
          venueId: current.id,
          isActive: !current.isActive,
        );
  }
}

// ── Overview tab ──────────────────────────────────────────────────────────────

class _OverviewTab extends StatelessWidget {
  final Venue venue;
  final bool isLoading;
  final VoidCallback onToggleStatus;

  const _OverviewTab({
    required this.venue,
    required this.isLoading,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero banner
          Container(
            width: double.infinity,
            height: 140,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
              image: venue.imageUrl != null
                  ? DecorationImage(
                      image: NetworkImage(venue.imageUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: venue.imageUrl == null
                ? Center(
                    child: Icon(Icons.stadium_rounded,
                        size: 56,
                        color: cs.primary.withValues(alpha: 0.4)),
                  )
                : null,
          ),
          const SizedBox(height: 20),

          // Info rows
          _InfoSection(
            isDark: isDark,
            children: [
              _InfoRow(
                icon: Icons.location_on_rounded,
                label: venue.address ?? venue.city,
                cs: cs,
                theme: theme,
              ),
              if (venue.description != null) ...[
                const SizedBox(height: 10),
                _InfoRow(
                  icon: Icons.info_outline_rounded,
                  label: venue.description!,
                  cs: cs,
                  theme: theme,
                ),
              ],
            ],
          ),

          const SizedBox(height: 16),

          // Active toggle
          _InfoSection(
            isDark: isDark,
            children: [
              Row(
                children: [
                  const Icon(Icons.power_settings_new_rounded,
                      size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Venue Status',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          venue.isActive
                              ? 'Visible to users'
                              : 'Hidden from users',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color:
                                cs.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isLoading)
                    const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    Switch(
                      value: venue.isActive,
                      onChanged: (_) => onToggleStatus(),
                      activeThumbColor: AppTheme.primaryTeal,
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _InfoSection extends StatelessWidget {
  final List<Widget> children;
  final bool isDark;
  const _InfoSection({required this.children, required this.isDark});

  @override
  Widget build(BuildContext context) {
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
        children: children,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final ColorScheme cs;
  final ThemeData theme;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.cs,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: cs.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: cs.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;
  const _EmptyState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: cs.onSurface.withValues(alpha: 0.15)),
          const SizedBox(height: 12),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.4),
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
