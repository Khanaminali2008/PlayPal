import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_badge.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_facility.dart';

/// Venue card widget shown in the venues listing screen.
///
/// Shows image (with badge + heart overlay), venue name, city, rating,
/// and up to 3 facility chips. Tapping navigates to the venue detail screen.
class VenueCard extends StatefulWidget {
  final Venue venue;
  final List<VenueFacility> facilities;

  /// Index in the list — used to assign badges deterministically.
  final int index;

  const VenueCard({
    super.key,
    required this.venue,
    this.facilities = const [],
    this.index = 0,
  });

  @override
  State<VenueCard> createState() => _VenueCardState();
}

class _VenueCardState extends State<VenueCard> {
  bool _isFavorited = false;

  Widget _badge() {
    return switch (widget.index % 3) {
      0 => const AppBadge.popular(),
      1 => const AppBadge.trending(),
      _ => const AppBadge.newVenue(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final venue = widget.venue;

    return GestureDetector(
      onTap: () => context.push('/venues/${venue.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image section ────────────────────────────────────────────────
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              child: Stack(
                children: [
                  // Hero image
                  Hero(
                    tag: 'venue_image_${venue.id}',
                    child: _VenueImage(imageUrl: venue.imageUrl),
                  ),

                  // Top left badge
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _badge(),
                  ),

                  // Top right heart
                  Positioned(
                    top: 8,
                    right: 8,
                    child: _HeartButton(
                      isFavorited: _isFavorited,
                      onTap: () =>
                          setState(() => _isFavorited = !_isFavorited),
                    ),
                  ),
                ],
              ),
            ),

            // ── Content section ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Venue name
                  Text(
                    venue.name,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),

                  // Location + rating row
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 13,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        child: Text(
                          venue.city,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(
                        Icons.star_rounded,
                        size: 14,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        venue.rating.toStringAsFixed(1),
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (venue.totalReviews > 0) ...[
                        const SizedBox(width: 2),
                        Text(
                          '(${venue.totalReviews})',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ],
                  ),

                  // Facility chips
                  if (widget.facilities.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _FacilityChipsRow(facilities: widget.facilities),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Image widget ──────────────────────────────────────────────────────────────

class _VenueImage extends StatelessWidget {
  final String? imageUrl;
  const _VenueImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        height: 190,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, __) => _shimmer(),
        errorWidget: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _shimmer() {
    return const _ShimmerBox(height: 190);
  }

  Widget _placeholder() {
    return Container(
      height: 190,
      width: double.infinity,
      color: AppColors.primaryLight,
      child: const Icon(
        Icons.stadium_rounded,
        size: 56,
        color: AppColors.primary,
      ),
    );
  }
}

// ── Heart button ──────────────────────────────────────────────────────────────

class _HeartButton extends StatelessWidget {
  final bool isFavorited;
  final VoidCallback onTap;

  const _HeartButton({required this.isFavorited, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(
          isFavorited ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          size: 18,
          color: isFavorited ? AppColors.primary : AppColors.textHint,
        ),
      ),
    );
  }
}

// ── Facility chips row ────────────────────────────────────────────────────────

class _FacilityChipsRow extends StatelessWidget {
  final List<VenueFacility> facilities;
  const _FacilityChipsRow({required this.facilities});

  IconData _iconFor(String iconName) {
    return switch (iconName.toLowerCase()) {
      'parking' => Icons.local_parking_rounded,
      'shower' || 'changing_room' || 'locker' => Icons.shower_rounded,
      'wifi' => Icons.wifi_rounded,
      'cafe' || 'cafeteria' || 'canteen' => Icons.local_cafe_rounded,
      'first_aid' || 'medical' => Icons.medical_services_rounded,
      'ac' || 'air_conditioning' => Icons.ac_unit_rounded,
      'lighting' || 'floodlight' => Icons.light_rounded,
      'cctv' || 'security' => Icons.security_rounded,
      'washroom' || 'toilet' => Icons.wc_rounded,
      'equipment' || 'gear' => Icons.sports_rounded,
      'spectator' || 'seating' => Icons.event_seat_rounded,
      _ => Icons.check_circle_outline_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final visible = facilities.take(3).toList();
    final extra = facilities.length - 3;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final f in visible)
          _SmallChip(
            icon: _iconFor(f.iconName),
            label: f.name,
          ),
        if (extra > 0)
          _SmallChip(
            icon: Icons.more_horiz_rounded,
            label: '+$extra',
          ),
      ],
    );
  }
}

class _SmallChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _SmallChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shimmer loading card ──────────────────────────────────────────────────────

/// A placeholder card shown while venue data loads. Matches VenueCard shape.
class VenueCardShimmer extends StatefulWidget {
  const VenueCardShimmer({super.key});

  @override
  State<VenueCardShimmer> createState() => _VenueCardShimmerState();
}

class _VenueCardShimmerState extends State<VenueCardShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.4, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) => Opacity(
        opacity: _animation.value,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image placeholder
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                child: Container(
                  height: 190,
                  width: double.infinity,
                  color: const Color(0xFFE8E8E8),
                ),
              ),
              // Content placeholder
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8E8E8),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 12,
                      width: 160,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8E8E8),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (int i = 0; i < 3; i++) ...[
                          Container(
                            height: 22,
                            width: 64,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8E8E8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          if (i < 2) const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Shimmer box utility ───────────────────────────────────────────────────────

class _ShimmerBox extends StatefulWidget {
  final double height;
  const _ShimmerBox({required this.height});

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _a;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
    _a = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _c, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      builder: (_, __) => Opacity(
        opacity: _a.value,
        child: Container(
          height: widget.height,
          width: double.infinity,
          color: const Color(0xFFE0E0E0),
        ),
      ),
    );
  }
}
