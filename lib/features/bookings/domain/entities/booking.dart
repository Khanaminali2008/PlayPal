import 'booking_status.dart';

/// Pure Dart domain entity representing a court booking.
///
/// Maps to the `bookings` table:
/// bookings(id, user_id, slot_id, match_id, total_amount,
///          payment_status, booking_status, created_at)
class Booking {
  final String id;
  final String userId;
  final String slotId;
  final String? matchId;
  final double totalAmount;
  final String? paymentStatus;
  final BookingStatus bookingStatus;
  final DateTime? createdAt;

  // Denormalised fields hydrated from joined queries for display purposes.
  final String? courtName;
  final String? venueName;
  final DateTime? slotStart;
  final DateTime? slotEnd;
  final String? sport;

  const Booking({
    required this.id,
    required this.userId,
    required this.slotId,
    this.matchId,
    required this.totalAmount,
    this.paymentStatus,
    required this.bookingStatus,
    this.createdAt,
    // Denormalised display fields.
    this.courtName,
    this.venueName,
    this.slotStart,
    this.slotEnd,
    this.sport,
  });

  Booking copyWith({
    String? id,
    String? userId,
    String? slotId,
    String? matchId,
    double? totalAmount,
    String? paymentStatus,
    BookingStatus? bookingStatus,
    DateTime? createdAt,
    String? courtName,
    String? venueName,
    DateTime? slotStart,
    DateTime? slotEnd,
    String? sport,
  }) {
    return Booking(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      slotId: slotId ?? this.slotId,
      matchId: matchId ?? this.matchId,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      bookingStatus: bookingStatus ?? this.bookingStatus,
      createdAt: createdAt ?? this.createdAt,
      courtName: courtName ?? this.courtName,
      venueName: venueName ?? this.venueName,
      slotStart: slotStart ?? this.slotStart,
      slotEnd: slotEnd ?? this.slotEnd,
      sport: sport ?? this.sport,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Booking && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Booking(id: $id, slotId: $slotId, status: ${bookingStatus.name})';
}
