import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme.dart';
import '../../domain/entities/venue.dart';
import '../providers/venue_provider.dart';
import '../widgets/court_card.dart';
import '../widgets/facility_chip.dart';
import '../widgets/rating_stars.dart';

/// Full venue detail screen showing image, info, facilities, and courts.
///
/// Receives [venueId] from the router. Lazily loads facilities + courts
/// via [venueFacilitiesProvider] and [venueCourtsProvider].
class VenueDetailScreen extends ConsumerWidget {
  final String venueId;

  const VenueDetailScreen({super.key, required this.venueId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venueAsync = ref.watch(venueDetailProvider(venueId));

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: venueAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _DetailError(message: e.toString()),
        data: (venue) => _VenueDetailBody(venue: venue),
      ),
    );
  }
}

// ── Body ──────────────────────────────────────────────────────────────────────

class _VenueDetailBody extends ConsumerWidget {
  final Venue venue;
  const _VenueDetailBody({required this.venue});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilitiesAsync = ref.watch(venueFacilitiesProvider(venue.id));
    final courtsAsync = ref.watch(venueCourtsProvider(venue.id));
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return CustomScrollView(
      slivers: [
        // ── Hero image + back button ─────────────────────────────────────
        SliverAppBar(
          expandedHeight: 260,
          pinned: true,
          backgroundColor: theme.scaffoldBackgroundColor,
          leading: Padding(
            padding: const EdgeInsets.all(8),
            child: CircleAvatar(
              backgroundColor:
                  isDark ? AppTheme.darkSurface : Colors.white,
              child: IconButton(
                icon: Icon(Icons.arrow_back_rounded,
                    color: cs.onSurface, size: 20),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
          flexibleSpace: FlexibleSpaceBar(
            background: Hero(
              tag: 'venue_image_${venue.id}',
              child: _HeroImage(imageUrl: venue.imageUrl, cs: cs),
            ),
          ),
        ),

        // ── Venue info card ───────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: _VenueInfoCard(venue: venue, theme: theme, cs: cs, isDark: isDark),
          ),
        ),

        // ── Facilities ────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
            child: _SectionHeader(
              icon: Icons.emoji_objects_rounded,
              title: 'Facilities',
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: facilitiesAsync.when(
              loading: () => const Center(
                  child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(),
              )),
              error: (e, _) => Text(
                e.toString(),
                style: TextStyle(color: cs.error, fontSize: 13),
              ),
              data: (facilities) {
                if (facilities.isEmpty) {
                  return Text(
                    'No facilities listed',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface.withOpacity(0.4),
                    ),
                  );
                }
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: facilities
                      .map((f) => FacilityChip(facility: f))
                      .toList(),
                );
              },
            ),
          ),
        ),

        // ── Courts ────────────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
            child: _SectionHeader(
              icon: Icons.sports_rounded,
              title: 'Courts',
            ),
          ),
        ),
        courtsAsync.when(
          loading: () => const SliverToBoxAdapter(
            child: Center(
                child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            )),
          ),
          error: (e, _) => SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                e.toString(),
                style: TextStyle(color: cs.error, fontSize: 13),
              ),
            ),
          ),
          data: (courts) {
            if (courts.isEmpty) {
              return SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                  child: Text(
                    'No courts listed',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: cs.onSurface.withOpacity(0.4),
                    ),
                  ),
                ),
              );
            }
            return SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: CourtCard(court: courts[index]),
                ),
                childCount: courts.length,
              ),
            );
          },
        ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 40)),
      ],
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _HeroImage extends StatelessWidget {
  final String? imageUrl;
  final ColorScheme cs;

  const _HeroImage({required this.imageUrl, required this.cs});

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withOpacity(0.35),
            cs.primary.withOpacity(0.15),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(Icons.stadium_rounded,
            size: 72, color: cs.primary.withOpacity(0.5)),
      ),
    );
  }
}

class _VenueInfoCard extends StatelessWidget {
  final Venue venue;
  final ThemeData theme;
  final ColorScheme cs;
  final bool isDark;

  const _VenueInfoCard({
    required this.venue,
    required this.theme,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Name
          Text(
            venue.name,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),

          // Rating row
          Row(
            children: [
              RatingStars(rating: venue.rating, size: 16),
              const SizedBox(width: 6),
              Text(
                venue.rating.toStringAsFixed(1),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFF59E0B),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '(${venue.totalReviews} review${venue.totalReviews == 1 ? '' : 's'})',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurface.withOpacity(0.45),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // Address
          if (venue.address != null && venue.address!.isNotEmpty) ...[
            _InfoRow(
              icon: Icons.location_on_rounded,
              text: venue.address!,
              cs: cs,
              theme: theme,
            ),
            const SizedBox(height: 10),
          ],

          // City
          _InfoRow(
            icon: Icons.location_city_rounded,
            text: venue.city,
            cs: cs,
            theme: theme,
          ),

          // Description
          if (venue.description != null &&
              venue.description!.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Text(
              venue.description!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cs.onSurface.withOpacity(0.7),
                height: 1.5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final ColorScheme cs;
  final ThemeData theme;

  const _InfoRow({
    required this.icon,
    required this.text,
    required this.cs,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: cs.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurface.withOpacity(0.75),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Row(
      children: [
        Icon(icon, color: cs.primary, size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _DetailError extends StatelessWidget {
  final String message;
  const _DetailError({required this.message});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, size: 52, color: cs.error),
          const SizedBox(height: 12),
          Text(message,
              style: TextStyle(color: cs.error),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Go back'),
          ),
        ],
      ),
    );
  }
}
