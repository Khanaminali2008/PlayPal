import 'package:flutter/material.dart';

import '../../../bookings/domain/entities/booking.dart';
import '../../../bookings/domain/entities/booking_status.dart';

/// Row tile for a single [Booking] in the owner's booking overview.
///
/// Shows court/venue name, slot time, amount, and status chip.
class OwnerBookingTile extends StatelessWidget {
  final Booking booking;

  const OwnerBookingTile({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          // Status icon dot
          _StatusDot(status: booking.bookingStatus),
          const SizedBox(width: 12),

          // Court + time
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.courtName ?? 'Unknown Court',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  booking.slotStart != null
                      ? _formatSlot(booking.slotStart!, booking.slotEnd)
                      : 'Time not available',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Amount + status chip
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '₹${booking.totalAmount.toStringAsFixed(0)}',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              _StatusChip(status: booking.bookingStatus),
            ],
          ),
        ],
      ),
    );
  }

  String _formatSlot(DateTime start, DateTime? end) {
    final date = '${start.day}/${start.month}';
    final startTime =
        '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}';
    if (end != null) {
      final endTime =
          '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}';
      return '$date  $startTime – $endTime';
    }
    return '$date  $startTime';
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _StatusDot extends StatelessWidget {
  final BookingStatus status;
  const _StatusDot({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: _color(status),
        shape: BoxShape.circle,
      ),
    );
  }

  Color _color(BookingStatus s) {
    switch (s) {
      case BookingStatus.confirmed:
        return const Color(0xFF0D9488);
      case BookingStatus.pending:
        return const Color(0xFFF97316);
      case BookingStatus.cancelled:
        return const Color(0xFFEF4444);
      case BookingStatus.completed:
        return const Color(0xFF6366F1);
    }
  }
}

class _StatusChip extends StatelessWidget {
  final BookingStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = _StatusDot(status: status)._color(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
