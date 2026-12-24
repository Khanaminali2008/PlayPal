import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/booking_status.dart';
import '../providers/booking_provider.dart';
import '../widgets/booking_card.dart';

/// Booking history screen — shows all bookings for the current user.
class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _load() {
    final userId = ref.read(authStateProvider).valueOrNull?.id;
    if (userId != null) {
      ref.read(bookingHistoryNotifierProvider.notifier).load(userId: userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookingsAsync = ref.watch(bookingHistoryNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'My Bookings',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary),
            onPressed: _load,
          ),
        ],
        bottom: PreferredSize(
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
              tabs: const [Tab(text: 'Upcoming'), Tab(text: 'History')],
            ),
          ),
        ),
      ),
      body: bookingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline_rounded, size: 52, color: AppColors.error),
                const SizedBox(height: 12),
                Text(e.toString(),
                    style: GoogleFonts.inter(fontSize: 13, color: AppColors.error),
                    textAlign: TextAlign.center),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: _load,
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
        ),
        data: (bookings) {
          final upcoming = bookings
              .where((b) =>
                  b.bookingStatus == BookingStatus.confirmed ||
                  b.bookingStatus == BookingStatus.pending)
              .toList();
          final past = bookings
              .where((b) =>
                  b.bookingStatus == BookingStatus.completed ||
                  b.bookingStatus == BookingStatus.cancelled)
              .toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _BookingList(
                bookings: upcoming,
                emptyEmoji: '📅',
                emptyTitle: 'No upcoming bookings',
                emptySubtitle: 'Book a court to get started',
                onTap: _openDetail,
              ),
              _BookingList(
                bookings: past,
                emptyEmoji: '🗓️',
                emptyTitle: 'No past bookings',
                emptySubtitle: 'Your completed bookings appear here',
                onTap: _openDetail,
              ),
            ],
          );
        },
      ),
    );
  }

  void _openDetail(Booking booking) {
    context.push('${AppRoutes.bookings}/${booking.id}', extra: booking);
  }
}

// ── Booking list ──────────────────────────────────────────────────────────────

class _BookingList extends StatelessWidget {
  final List<Booking> bookings;
  final String emptyEmoji;
  final String emptyTitle;
  final String emptySubtitle;
  final ValueChanged<Booking> onTap;

  const _BookingList({
    required this.bookings,
    required this.emptyEmoji,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (bookings.isEmpty) {
      return EmptyStateWidget(
        emoji: emptyEmoji,
        title: emptyTitle,
        subtitle: emptySubtitle,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      itemCount: bookings.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: BookingCard(booking: bookings[i], onTap: () => onTap(bookings[i])),
      ),
    );
  }
}
