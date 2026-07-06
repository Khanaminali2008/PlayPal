import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/booking_status.dart';
import '../providers/booking_provider.dart';

/// Booking detail screen.
///
/// Receives a [Booking] object via GoRouter `extra`, avoiding a redundant
/// network round-trip. Shows full booking info and a cancel button when
/// the booking is still cancellable.
class BookingDetailScreen extends ConsumerWidget {
  final Booking booking;

  const BookingDetailScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final controllerState = ref.watch(bookingControllerProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Booking Details',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status hero card
            _StatusHeroCard(booking: booking, theme: theme, cs: cs, isDark: isDark),
            const SizedBox(height: 20),

            // Booking ID
            _DetailSection(
              title: 'Booking ID',
              child: _MonospaceText(booking.id, cs: cs, theme: theme),
            ),
            const SizedBox(height: 16),

            // Court & venue
            _DetailSection(
              title: 'Court & Venue',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow(
                    icon: Icons.sports_rounded,
                    label: booking.courtName ?? 'Court',
                    sub: booking.sport,
                    cs: cs,
                    theme: theme,
                  ),
                  if (booking.venueName != null) ...[
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.stadium_rounded,
                      label: booking.venueName!,
                      cs: cs,
                      theme: theme,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Slot time
            _DetailSection(
              title: 'Slot Time',
              child: _InfoRow(
                icon: Icons.schedule_rounded,
                label: _formatDateRange(booking.slotStart, booking.slotEnd),
                cs: cs,
                theme: theme,
              ),
            ),
            const SizedBox(height: 16),

            // Amount
            _DetailSection(
              title: 'Amount',
              child: _InfoRow(
                icon: Icons.currency_rupee_rounded,
                label: '₹${booking.totalAmount.toStringAsFixed(0)}',
                sub: 'Payment: ${booking.paymentStatus ?? 'pending'}',
                cs: cs,
                theme: theme,
              ),
            ),
            const SizedBox(height: 16),

            // Booked on date
            if (booking.createdAt != null)
              _DetailSection(
                title: 'Booked On',
                child: _InfoRow(
                  icon: Icons.calendar_today_rounded,
                  label: _formatDate(booking.createdAt!),
                  cs: cs,
                  theme: theme,
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: booking.bookingStatus.isCancellable
          ? _CancelBar(
              booking: booking,
              isLoading: controllerState.isLoading,
              onCancel: () => _handleCancel(context, ref),
              isDark: isDark,
              cs: cs,
            )
          : null,
    );
  }

  Future<void> _handleCancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text(
          'Are you sure you want to cancel this booking? '
          'The slot will be released back to available.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Booking'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(ctx).colorScheme.error,
            ),
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final userId = ref.read(authStateProvider).valueOrNull?.id ?? '';
    final success = await ref.read(bookingControllerProvider.notifier).cancel(
          bookingId: booking.id,
          userId: userId,
        );

    if (!context.mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Booking cancelled.'),
          backgroundColor: AppTheme.primaryTeal,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      context.pop();
    } else {
      final err = ref.read(bookingControllerProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err?.toString() ?? 'Cancellation failed.'),
          backgroundColor: Theme.of(context).colorScheme.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  String _formatDateRange(DateTime? start, DateTime? end) {
    if (start == null) return 'Time unavailable';
    final date =
        '${start.day} ${_month(start.month)} ${start.year}';
    final from = _time(start);
    final to = end != null ? ' – ${_time(end)}' : '';
    return '$date · $from$to';
  }

  String _formatDate(DateTime dt) {
    return '${dt.day} ${_month(dt.month)} ${dt.year}, ${_time(dt)}';
  }

  String _time(DateTime dt) {
    final h = dt.hour;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour = h > 12 ? h - 12 : (h == 0 ? 12 : h);
    return '$hour:$m $period';
  }

  String _month(int m) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[m - 1];
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _StatusHeroCard extends StatelessWidget {
  final Booking booking;
  final ThemeData theme;
  final ColorScheme cs;
  final bool isDark;

  const _StatusHeroCard({
    required this.booking,
    required this.theme,
    required this.cs,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = _statusStyle(booking.bookingStatus);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: fg, size: 48),
          const SizedBox(height: 12),
          Text(
            booking.bookingStatus.label,
            style: theme.textTheme.titleLarge?.copyWith(
              color: fg,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _subtitle(booking.bookingStatus),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: fg.withValues(alpha: 0.75),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  (Color, Color, IconData) _statusStyle(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return (
          const Color(0xFF0D9488).withValues(alpha: 0.1),
          const Color(0xFF0D9488),
          Icons.check_circle_rounded,
        );
      case BookingStatus.pending:
        return (
          const Color(0xFFF59E0B).withValues(alpha: 0.1),
          const Color(0xFFF59E0B),
          Icons.hourglass_empty_rounded,
        );
      case BookingStatus.cancelled:
        return (
          const Color(0xFFEF4444).withValues(alpha: 0.1),
          const Color(0xFFEF4444),
          Icons.cancel_rounded,
        );
      case BookingStatus.completed:
        return (
          const Color(0xFF6366F1).withValues(alpha: 0.1),
          const Color(0xFF6366F1),
          Icons.task_alt_rounded,
        );
    }
  }

  String _subtitle(BookingStatus status) {
    switch (status) {
      case BookingStatus.confirmed:
        return 'Your court is reserved. See you there!';
      case BookingStatus.pending:
        return 'Awaiting confirmation from the venue.';
      case BookingStatus.cancelled:
        return 'This booking has been cancelled.';
      case BookingStatus.completed:
        return 'This session has been completed.';
    }
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final Widget child;
  const _DetailSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return Container(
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
        children: [
          Text(
            title.toUpperCase(),
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: cs.onSurface.withValues(alpha: 0.4),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? sub;
  final ColorScheme cs;
  final ThemeData theme;

  const _InfoRow({
    required this.icon,
    required this.label,
    this.sub,
    required this.cs,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: cs.primary, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: cs.onSurface,
                ),
              ),
              if (sub != null)
                Text(
                  sub!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.55),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonospaceText extends StatelessWidget {
  final String text;
  final ColorScheme cs;
  final ThemeData theme;
  const _MonospaceText(this.text, {required this.cs, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontFamily: 'monospace',
        color: cs.onSurface.withValues(alpha: 0.6),
        fontSize: 12,
      ),
    );
  }
}

class _CancelBar extends StatelessWidget {
  final Booking booking;
  final bool isLoading;
  final VoidCallback onCancel;
  final bool isDark;
  final ColorScheme cs;

  const _CancelBar({
    required this.booking,
    required this.isLoading,
    required this.onCancel,
    required this.isDark,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
          ),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: isLoading ? null : onCancel,
          style: OutlinedButton.styleFrom(
            foregroundColor: cs.error,
            side: BorderSide(color: cs.error),
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: isLoading
              ? SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: cs.error,
                  ),
                )
              : const Icon(Icons.cancel_outlined),
          label: const Text('Cancel Booking'),
        ),
      ),
    );
  }
}
