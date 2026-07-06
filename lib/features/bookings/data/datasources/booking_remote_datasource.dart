import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/booking_model.dart';
import '../models/slot_model.dart';

/// Abstract remote data source for booking operations.
abstract class BookingRemoteDataSource {
  Future<List<SlotModel>> getSlotsByCourt({required String courtId});
  Future<List<BookingModel>> getBookingsByUser({required String userId});
  Future<BookingModel> getBookingById({required String bookingId});
  Future<BookingModel> createBooking({
    required String userId,
    required String slotId,
    required double totalAmount,
  });
  Future<BookingModel> cancelBooking({required String bookingId});
}

/// Supabase implementation of [BookingRemoteDataSource].
class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  final SupabaseClient _client;

  BookingRemoteDataSourceImpl(this._client);

  // ── slots ──────────────────────────────────────────────────────────────────

  @override
  Future<List<SlotModel>> getSlotsByCourt({required String courtId}) async {
    final data = await _client
        .from('slots')
        .select()
        .eq('court_id', courtId)
        .order('start_datetime', ascending: true);

    return data
        .map((row) => SlotModel.fromJson(row))
        .toList();
  }

  // ── bookings ───────────────────────────────────────────────────────────────

  /// Joins slots → courts → venues to hydrate denormalised display fields.
  @override
  Future<List<BookingModel>> getBookingsByUser({
    required String userId,
  }) async {
    final data = await _client
        .from('bookings')
        .select('*, slots(*, courts(*, venues(*)))')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return data
        .map((row) => BookingModel.fromJson(row))
        .toList();
  }

  @override
  Future<BookingModel> getBookingById({required String bookingId}) async {
    final data = await _client
        .from('bookings')
        .select('*, slots(*, courts(*, venues(*)))')
        .eq('id', bookingId)
        .single();

    return BookingModel.fromJson(data);
  }

  /// Creates a booking row and atomically updates the slot status to 'booked'.
  ///
  /// Supabase RLS / triggers should handle concurrency; this does a
  /// sequential insert + update in the same client call for simplicity.
  @override
  Future<BookingModel> createBooking({
    required String userId,
    required String slotId,
    required double totalAmount,
  }) async {
    // 1. Insert booking row.
    final bookingData = await _client
        .from('bookings')
        .insert({
          'user_id': userId,
          'slot_id': slotId,
          'total_amount': totalAmount,
          'booking_status': 'confirmed',
          'payment_status': 'pending',
        })
        .select('*, slots(*, courts(*, venues(*)))')
        .single();

    // 2. Mark the slot as 'booked' so it can no longer be selected.
    await _client
        .from('slots')
        .update({'status': 'booked'})
        .eq('id', slotId);

    return BookingModel.fromJson(bookingData);
  }

  /// Cancels a booking by setting booking_status = 'cancelled' and
  /// releasing the slot back to 'available'.
  @override
  Future<BookingModel> cancelBooking({required String bookingId}) async {
    // 1. Fetch the booking to get the slot ID.
    final existing = await _client
        .from('bookings')
        .select('slot_id')
        .eq('id', bookingId)
        .single();

    final slotId = existing['slot_id'] as String;

    // 2. Update booking status.
    final bookingData = await _client
        .from('bookings')
        .update({'booking_status': 'cancelled'})
        .eq('id', bookingId)
        .select('*, slots(*, courts(*, venues(*)))')
        .single();

    // 3. Release the slot back to available.
    await _client
        .from('slots')
        .update({'status': 'available'})
        .eq('id', slotId);

    return BookingModel.fromJson(bookingData);
  }
}
