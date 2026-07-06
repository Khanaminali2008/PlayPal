import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../app/theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/slot.dart';
import '../providers/booking_provider.dart';
import '../widgets/slot_tile.dart';

/// Screen that lists all time slots for a given court and lets the user
/// select one and confirm a booking.
///
/// Receives [courtId], [courtName], [sport], and [hourlyPrice] from the router.
class SlotsScreen extends ConsumerStatefulWidget {
  final String courtId;
  final String courtName;
  final String sport;
  final double hourlyPrice;

  const SlotsScreen({
    super.key,
    required this.courtId,
    required this.courtName,
    required this.sport,
    required this.hourlyPrice,
  });

  @override
  ConsumerState<SlotsScreen> createState() => _SlotsScreenState();
}

class _SlotsScreenState extends ConsumerState<SlotsScreen> {
  Slot? _selectedSlot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final slotsAsync = ref.watch(slotsProvider(widget.courtId));
    final bookingState = ref.watch(bookingControllerProvider);
    final isBooking = bookingState.isLoading;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.courtName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.sport,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.primary,
              ),
            ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: slotsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorState(
          message: e.toString(),
          onRetry: () => ref.invalidate(slotsProvider(widget.courtId)),
        ),
        data: (slots) => _SlotsBody(
          slots: slots,
          selectedSlot: _selectedSlot,
          onSlotSelected: (slot) => setState(() => _selectedSlot = slot),
          theme: theme,
          cs: cs,
          isDark: isDark,
        ),
      ),
      bottomNavigationBar: _BottomBar(
        selectedSlot: _selectedSlot,
        hourlyPrice: widget.hourlyPrice,
        isBooking: isBooking,
        onBook: _handleBook,
        theme: theme,
        cs: cs,
        isDark: isDark,
      ),
    );
  }

  Future<void> _handleBook() async {
    final slot = _selectedSlot;
    if (slot == null) return;

    final authUser = ref.read(authStateProvider).valueOrNull;
    if (authUser == null) {
      _showSnack('You must be logged in to book.', isError: true);
      return;
    }

    final durationHours = slot.duration.inMinutes / 60.0;
    final total = widget.hourlyPrice * durationHours;

    final booking = await ref.read(bookingControllerProvider.notifier).book(
          userId: authUser.id,
          slotId: slot.id,
          totalAmount: total,
        );

    if (!mounted) return;

    if (booking != null) {
      _showSnack('Booking confirmed! 🎉');
      // Navigate to booking detail.
      context.push(
        '${AppRoutes.bookings}/${booking.id}',
        extra: booking,
      );
    } else {
      final err = ref.read(bookingControllerProvider).error;
      _showSnack(err?.toString() ?? 'Booking failed.', isError: true);
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor:
            isError ? Theme.of(context).colorScheme.error : AppTheme.primaryTeal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// ── Body ──────────────────────────────────────────────────────────────────────

class _SlotsBody extends StatelessWidget {
  final List<Slot> slots;
  final Slot? selectedSlot;
  final ValueChanged<Slot> onSlotSelected;
  final ThemeData theme;
  final ColorScheme cs;
  final bool isDark;

  const _SlotsBody({
    required this.slots,
    required this.selectedSlot,
    required this.onSlotSelected,
    required this.theme,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) {
      return _EmptySlots(cs: cs, theme: theme);
    }

    // Group slots by date for sectioned display.
    final grouped = <String, List<Slot>>{};
    for (final slot in slots) {
      final key = _dateKey(slot.startDatetime);
      grouped.putIfAbsent(key, () => []).add(slot);
    }

    final available = slots.where((s) => s.isBookable).length;
    final total = slots.length;

    return CustomScrollView(
      slivers: [
        // Legend + summary
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _LegendRow(cs: cs, theme: theme),
                const SizedBox(height: 8),
                Text(
                  '$available of $total slots available',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Date-grouped slot list
        for (final entry in grouped.entries) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                entry.key,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: cs.onSurface.withValues(alpha: 0.65),
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final slot = entry.value[index];
                return Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: SlotTile(
                    slot: slot,
                    isSelected: selectedSlot?.id == slot.id,
                    onTap: () => onSlotSelected(slot),
                  ),
                );
              },
              childCount: entry.value.length,
            ),
          ),
        ],

        const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
      ],
    );
  }

  String _dateKey(DateTime dt) {
    const days = [
      'Monday', 'Tuesday', 'Wednesday', 'Thursday',
      'Friday', 'Saturday', 'Sunday'
    ];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'Today';
    }
    final tomorrow = now.add(const Duration(days: 1));
    if (dt.year == tomorrow.year &&
        dt.month == tomorrow.month &&
        dt.day == tomorrow.day) {
      return 'Tomorrow';
    }
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]}';
  }
}

// ── Bottom confirmation bar ───────────────────────────────────────────────────

class _BottomBar extends StatelessWidget {
  final Slot? selectedSlot;
  final double hourlyPrice;
  final bool isBooking;
  final VoidCallback onBook;
  final ThemeData theme;
  final ColorScheme cs;
  final bool isDark;

  const _BottomBar({
    required this.selectedSlot,
    required this.hourlyPrice,
    required this.isBooking,
    required this.onBook,
    required this.theme,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final slot = selectedSlot;
    final durationHours = slot != null
        ? slot.duration.inMinutes / 60.0
        : 0.0;
    final total = hourlyPrice * durationHours;

    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
          ),
        ),
        boxShadow: isDark
            ? []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (slot != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Selected: ${_fmt(slot.startDatetime)} – ${_fmt(slot.endDatetime)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                Text(
                  '₹${total.toStringAsFixed(0)}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: cs.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: slot == null || isBooking ? null : onBook,
              child: isBooking
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      slot == null ? 'Select a Slot' : 'Confirm Booking',
                    ),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(DateTime dt) {
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$hour:$m $period';
  }
}

// ── Helper widgets ─────────────────────────────────────────────────────────────

class _LegendRow extends StatelessWidget {
  final ColorScheme cs;
  final ThemeData theme;
  const _LegendRow({required this.cs, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _LegendDot(color: cs.primary),
        const SizedBox(width: 4),
        Text('Available', style: theme.textTheme.bodySmall),
        const SizedBox(width: 14),
        _LegendDot(color: cs.error.withValues(alpha: 0.7)),
        const SizedBox(width: 4),
        Text('Unavailable', style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  const _LegendDot({required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class _EmptySlots extends StatelessWidget {
  final ColorScheme cs;
  final ThemeData theme;
  const _EmptySlots({required this.cs, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.event_busy_rounded, size: 60, color: cs.onSurface.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text(
            'No slots available',
            style: theme.textTheme.titleMedium?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Check back later for available time slots',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorState({required this.message, required this.onRetry});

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
