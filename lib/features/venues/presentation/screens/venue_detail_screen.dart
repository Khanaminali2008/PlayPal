import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/court.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_facility.dart';
import '../providers/venue_provider.dart';

/// Full venue detail screen — shows hero image, info, facilities, courts,
/// a date/slot picker, and a fixed bottom booking bar.
class VenueDetailScreen extends ConsumerWidget {
  final String venueId;
  const VenueDetailScreen({super.key, required this.venueId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final venueAsync = ref.watch(venueDetailProvider(venueId));

    return Scaffold(
      backgroundColor: Colors.white,
      body: venueAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => _DetailError(
          message: e.toString(),
          onBack: () => context.pop(),
        ),
        data: (venue) => _VenueDetailBody(venue: venue),
      ),
    );
  }
}

// ── Body ──────────────────────────────────────────────────────────────────────

class _VenueDetailBody extends ConsumerStatefulWidget {
  final Venue venue;
  const _VenueDetailBody({required this.venue});

  @override
  ConsumerState<_VenueDetailBody> createState() => _VenueDetailBodyState();
}

class _VenueDetailBodyState extends ConsumerState<_VenueDetailBody> {
  bool _isFavorited = false;
  bool _descExpanded = false;
  int _selectedDateIndex = 0;
  String? _selectedSlotId;

  // Generate next 7 days
  late final List<DateTime> _dates = List.generate(
    7,
    (i) => DateTime.now().add(Duration(days: i)),
  );

  // Mock time slots — in a real app these come from the selected court
  late final List<_TimeSlot> _slots = const [
    _TimeSlot('s1', '6:00 AM', '7:00 AM', 800, false),
    _TimeSlot('s2', '7:00 AM', '8:00 AM', 800, true),
    _TimeSlot('s3', '8:00 AM', '9:00 AM', 1000, false),
    _TimeSlot('s4', '9:00 AM', '10:00 AM', 1000, false),
    _TimeSlot('s5', '10:00 AM', '11:00 AM', 1200, true),
    _TimeSlot('s6', '11:00 AM', '12:00 PM', 1200, false),
    _TimeSlot('s7', '4:00 PM', '5:00 PM', 1000, false),
    _TimeSlot('s8', '5:00 PM', '6:00 PM', 1000, false),
    _TimeSlot('s9', '6:00 PM', '7:00 PM', 1400, true),
    _TimeSlot('s10', '7:00 PM', '8:00 PM', 1400, false),
  ];

  double get _selectedPrice {
    if (_selectedSlotId == null) return 0;
    final slot = _slots.firstWhere(
      (s) => s.id == _selectedSlotId,
      orElse: () => _slots.first,
    );
    return slot.price.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final facilitiesAsync =
        ref.watch(venueFacilitiesProvider(widget.venue.id));
    final courtsAsync = ref.watch(venueCourtsProvider(widget.venue.id));
    final venue = widget.venue;

    return Stack(
      children: [
        // ── Scrollable content ──────────────────────────────────────────────
        CustomScrollView(
          slivers: [
            // ── Hero image ────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: _HeroSection(
                venue: venue,
                isFavorited: _isFavorited,
                onFavorite: () =>
                    setState(() => _isFavorited = !_isFavorited),
              ),
            ),

            // ── Rating + location row ──────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: _RatingRow(venue: venue),
              ),
            ),

            // ── Facilities icon row ────────────────────────────────────────
            SliverToBoxAdapter(
              child: facilitiesAsync.maybeWhen(
                data: (f) => f.isEmpty
                    ? const SizedBox.shrink()
                    : _FacilitiesIconRow(facilities: f),
                orElse: () => const SizedBox.shrink(),
              ),
            ),

            // ── About ──────────────────────────────────────────────────────
            if (venue.description != null &&
                venue.description!.isNotEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: _AboutSection(
                    description: venue.description!,
                    expanded: _descExpanded,
                    onToggle: () =>
                        setState(() => _descExpanded = !_descExpanded),
                  ),
                ),
              ),

            // ── Courts sports chips ────────────────────────────────────────
            SliverToBoxAdapter(
              child: courtsAsync.maybeWhen(
                data: (courts) => courts.isEmpty
                    ? const SizedBox.shrink()
                    : _SportChipsSection(courts: courts),
                orElse: () => const SizedBox.shrink(),
              ),
            ),

            // ── Date picker ────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Text(
                  'Select Date & Time',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: _DatePickerRow(
                dates: _dates,
                selectedIndex: _selectedDateIndex,
                onSelect: (i) => setState(() => _selectedDateIndex = i),
              ),
            ),

            // ── Time slots ────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: _SlotGrid(
                  slots: _slots,
                  selectedSlotId: _selectedSlotId,
                  onSelect: (id) => setState(() => _selectedSlotId = id),
                ),
              ),
            ),

            // Bottom padding for fixed bar
            const SliverPadding(padding: EdgeInsets.only(bottom: 96)),
          ],
        ),

        // ── Fixed bottom booking bar ────────────────────────────────────────
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _BookingBar(
            price: _selectedPrice,
            enabled: _selectedSlotId != null,
          ),
        ),
      ],
    );
  }
}

// ── Hero image section ────────────────────────────────────────────────────────

class _HeroSection extends StatelessWidget {
  final Venue venue;
  final bool isFavorited;
  final VoidCallback onFavorite;

  const _HeroSection({
    required this.venue,
    required this.isFavorited,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image
          Hero(
            tag: 'venue_image_${venue.id}',
            child: _HeroImage(imageUrl: venue.imageUrl),
          ),

          // Gradient overlay at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 140,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.transparent, Color(0x99000000)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Venue name on gradient
          Positioned(
            left: 16,
            right: 60,
            bottom: 16,
            child: Text(
              venue.name,
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Top left back button
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 12,
            child: _CircleIconButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => context.pop(),
            ),
          ),

          // Top right share + heart
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 12,
            child: Row(
              children: [
                _CircleIconButton(
                  icon: Icons.share_rounded,
                  onTap: () {},
                ),
                const SizedBox(width: 8),
                _CircleIconButton(
                  icon: isFavorited
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  iconColor: isFavorited ? AppColors.primary : Colors.black87,
                  onTap: onFavorite,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  final String? imageUrl;
  const _HeroImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        fit: BoxFit.cover,
        width: double.infinity,
        placeholder: (_, __) => Container(color: AppColors.primaryLight),
        errorWidget: (_, __, ___) => _placeholder(),
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      color: AppColors.primaryLight,
      child: const Icon(
        Icons.stadium_rounded,
        size: 72,
        color: AppColors.primary,
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;

  const _CircleIconButton({
    required this.icon,
    required this.onTap,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Color(0x20000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 20,
          color: iconColor ?? Colors.black87,
        ),
      ),
    );
  }
}

// ── Rating row ────────────────────────────────────────────────────────────────

class _RatingRow extends StatelessWidget {
  final Venue venue;
  const _RatingRow({required this.venue});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 18),
        const SizedBox(width: 4),
        Text(
          venue.rating.toStringAsFixed(1),
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '(${venue.totalReviews} review${venue.totalReviews == 1 ? '' : 's'})',
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 16),
        const SizedBox(width: 4),
        Text(
          venue.city,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.primary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ── Facilities icon row ───────────────────────────────────────────────────────

class _FacilitiesIconRow extends StatelessWidget {
  final List<VenueFacility> facilities;
  const _FacilitiesIconRow({required this.facilities});

  IconData _iconFor(String name) {
    return switch (name.toLowerCase()) {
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
      _ => Icons.check_circle_outline_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Text(
            'Facilities',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        SizedBox(
          height: 76,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: facilities.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final f = facilities[i];
              return SizedBox(
                width: 60,
                child: Column(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        _iconFor(f.iconName),
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      f.name,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── About section ─────────────────────────────────────────────────────────────

class _AboutSection extends StatelessWidget {
  final String description;
  final bool expanded;
  final VoidCallback onToggle;

  const _AboutSection({
    required this.description,
    required this.expanded,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
          maxLines: expanded ? null : 2,
          overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onToggle,
          child: Text(
            expanded ? 'Show less' : 'Read more',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Sport chips section ───────────────────────────────────────────────────────

class _SportChipsSection extends StatelessWidget {
  final List<Court> courts;
  const _SportChipsSection({required this.courts});

  @override
  Widget build(BuildContext context) {
    final sports = courts.map((c) => c.sportType).toSet().toList();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Sports',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: sports
                .map(
                  (s) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      s,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ── Date picker row ───────────────────────────────────────────────────────────

class _DatePickerRow extends StatelessWidget {
  final List<DateTime> dates;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _DatePickerRow({
    required this.dates,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: dates.length,
        itemBuilder: (_, i) {
          final date = dates[i];
          final isSelected = selectedIndex == i;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 56,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : const Color(0xFFE0E0E0),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    DateFormat('EEE').format(date),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: isSelected ? Colors.white70 : AppColors.textHint,
                    ),
                  ),
                  Text(
                    DateFormat('d').format(date),
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    DateFormat('MMM').format(date),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: isSelected ? Colors.white70 : AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Slot grid ─────────────────────────────────────────────────────────────────

class _TimeSlot {
  final String id;
  final String startTime;
  final String endTime;
  final int price;
  final bool isBooked;

  const _TimeSlot(
      this.id, this.startTime, this.endTime, this.price, this.isBooked);
}

class _SlotGrid extends StatelessWidget {
  final List<_TimeSlot> slots;
  final String? selectedSlotId;
  final ValueChanged<String> onSelect;

  const _SlotGrid({
    required this.slots,
    required this.selectedSlotId,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.8,
      ),
      itemCount: slots.length,
      itemBuilder: (_, i) {
        final slot = slots[i];
        final isSelected = selectedSlotId == slot.id;
        final isBooked = slot.isBooked;

        Color bgColor;
        Color borderColor;
        Color textColor;

        if (isBooked) {
          bgColor = const Color(0xFFF0F0F0);
          borderColor = const Color(0xFFDDDDDD);
          textColor = AppColors.textHint;
        } else if (isSelected) {
          bgColor = AppColors.primary;
          borderColor = AppColors.primary;
          textColor = Colors.white;
        } else {
          bgColor = Colors.white;
          borderColor = AppColors.primary;
          textColor = AppColors.primary;
        }

        return GestureDetector(
          onTap: isBooked ? null : () => onSelect(slot.id),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${slot.startTime} – ${slot.endTime}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: textColor,
                    fontWeight: FontWeight.w500,
                    decoration:
                        isBooked ? TextDecoration.lineThrough : null,
                  ),
                  textAlign: TextAlign.center,
                ),
                Text(
                  'PKR ${slot.price}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    decoration:
                        isBooked ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Bottom booking bar ────────────────────────────────────────────────────────

class _BookingBar extends StatelessWidget {
  final double price;
  final bool enabled;

  const _BookingBar({required this.price, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                enabled
                    ? 'PKR ${price.toInt()}'
                    : 'Select a slot',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: enabled
                      ? AppColors.primary
                      : AppColors.textHint,
                ),
              ),
              if (enabled)
                Text(
                  'per hour',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.38,
            height: 48,
            child: ElevatedButton(
              onPressed: enabled ? () {} : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: const Color(0xFFCCCCCC),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Text(
                'Continue',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Error widget ──────────────────────────────────────────────────────────────

class _DetailError extends StatelessWidget {
  final String message;
  final VoidCallback onBack;

  const _DetailError({required this.message, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 52, color: AppColors.error),
          const SizedBox(height: 12),
          Text(
            message,
            style: GoogleFonts.inter(fontSize: 13, color: AppColors.error),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: onBack,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
            ),
            child: const Text('Go back'),
          ),
        ],
      ),
    );
  }
}
