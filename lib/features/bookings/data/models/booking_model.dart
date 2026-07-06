import '../../domain/entities/booking.dart';
import '../../domain/entities/booking_status.dart';

/// Data model extending [Booking] with JSON serialisation for Supabase rows.
///
/// Schema: bookings(id, user_id, slot_id, match_id, total_amount,
///                  payment_status, booking_status, created_at)
///
/// The datasource may join slots → courts → venues so the denormalised
/// display fields (courtName, venueName, slotStart, slotEnd, sport) are
/// populated from the nested response when available.
class BookingModel extends Booking {
  const BookingModel({
    required super.id,
    required super.userId,
    required super.slotId,
    super.matchId,
    required super.totalAmount,
    super.paymentStatus,
    required super.bookingStatus,
    super.createdAt,
    super.courtName,
    super.venueName,
    super.slotStart,
    super.slotEnd,
    super.sport,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    // Nested slot row (from a Supabase join: slots(*, courts(*,venues(*))))
    final slotJson = json['slots'] as Map<String, dynamic>?;
    final courtJson = slotJson?['courts'] as Map<String, dynamic>?;
    final venueJson = courtJson?['venues'] as Map<String, dynamic>?;

    return BookingModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      slotId: json['slot_id'] as String,
      matchId: json['match_id'] as String?,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: json['payment_status'] as String?,
      bookingStatus: BookingStatus.fromString(json['booking_status'] as String?),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String).toLocal()
          : null,
      // Denormalised from joins.
      courtName: courtJson?['name'] as String?,
      venueName: venueJson?['name'] as String?,
      slotStart: slotJson?['start_datetime'] != null
          ? DateTime.parse(slotJson!['start_datetime'] as String).toLocal()
          : null,
      slotEnd: slotJson?['end_datetime'] != null
          ? DateTime.parse(slotJson!['end_datetime'] as String).toLocal()
          : null,
      sport: courtJson?['sport'] as String?,
    );
  }

  /// Minimal payload for inserting a new booking row.
  Map<String, dynamic> toInsertJson() {
    return {
      'user_id': userId,
      'slot_id': slotId,
      'total_amount': totalAmount,
      'booking_status': BookingStatus.confirmed.dbValue,
      'payment_status': 'pending',
    };
  }
}
