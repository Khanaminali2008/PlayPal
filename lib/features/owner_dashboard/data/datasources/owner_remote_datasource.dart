import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../bookings/data/models/booking_model.dart';
import '../../../venues/data/models/court_model.dart';
import '../../../venues/data/models/venue_model.dart';
import '../../../venues/domain/entities/court_type.dart';

/// Abstract remote data source for owner-scoped operations.
abstract class OwnerRemoteDataSource {
  Future<List<VenueModel>> getOwnerVenues();
  Future<List<CourtModel>> getVenueCourts({required String venueId});
  Future<List<BookingModel>> getVenueBookings({required String venueId});
  Future<CourtModel> toggleCourtAvailability({
    required String courtId,
    required bool isAvailable,
  });
  Future<VenueModel> updateVenueStatus({
    required String venueId,
    required bool isActive,
  });
}

/// Supabase implementation of [OwnerRemoteDataSource].
///
/// All write operations rely on Supabase RLS to restrict access to the
/// authenticated owner. Reads are scoped by `owner_id` for a belt-and-braces
/// filter on top of RLS.
class OwnerRemoteDataSourceImpl implements OwnerRemoteDataSource {
  final SupabaseClient _client;
  OwnerRemoteDataSourceImpl(this._client);

  // ── venues ─────────────────────────────────────────────────────────────────

  @override
  Future<List<VenueModel>> getOwnerVenues() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final data = await _client
        .from('venues')
        .select()
        .eq('owner_id', userId)
        .order('name', ascending: true);

    return data.map((r) => VenueModel.fromJson(r)).toList();
  }

  @override
  Future<VenueModel> updateVenueStatus({
    required String venueId,
    required bool isActive,
  }) async {
    final data = await _client
        .from('venues')
        .update({'is_active': isActive})
        .eq('id', venueId)
        .select()
        .single();
    return VenueModel.fromJson(data);
  }

  // ── courts ─────────────────────────────────────────────────────────────────

  @override
  Future<List<CourtModel>> getVenueCourts({required String venueId}) async {
    final data = await _client
        .from('courts')
        .select()
        .eq('venue_id', venueId)
        .order('name', ascending: true);

    return data.map(_courtFromRow).toList();
  }

  @override
  Future<CourtModel> toggleCourtAvailability({
    required String courtId,
    required bool isAvailable,
  }) async {
    final data = await _client
        .from('courts')
        .update({'is_available': isAvailable})
        .eq('id', courtId)
        .select()
        .single();
    return _courtFromRow(data);
  }

  // ── bookings ───────────────────────────────────────────────────────────────

  @override
  Future<List<BookingModel>> getVenueBookings({
    required String venueId,
  }) async {
    // Step 1: court IDs in this venue.
    final courtRows = await _client
        .from('courts')
        .select('id')
        .eq('venue_id', venueId);
    final courtIds = courtRows.map((r) => r['id'] as String).toList();
    if (courtIds.isEmpty) return [];

    // Step 2: slot IDs for those courts.
    final slotRows = await _client
        .from('slots')
        .select('id')
        .inFilter('court_id', courtIds);
    final slotIds = slotRows.map((r) => r['id'] as String).toList();
    if (slotIds.isEmpty) return [];

    // Step 3: bookings for those slots with full join for display fields.
    final data = await _client
        .from('bookings')
        .select('*, slots(*, courts(*, venues(*)))')
        .inFilter('slot_id', slotIds)
        .order('created_at', ascending: false);

    return data.map((r) => BookingModel.fromJson(r)).toList();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Deserialises a raw `courts` row using the actual schema column names.
  ///
  /// Schema: courts(id, venue_id, name, sport_type, court_type,
  ///                price_per_hour, is_available, created_at, updated_at)
  CourtModel _courtFromRow(Map<String, dynamic> row) {
    return CourtModel(
      id: row['id'] as String,
      venueId: row['venue_id'] as String,
      name: row['name'] as String,
      // Support both `sport_type` (schema) and `sport` (legacy CourtModel).
      sportType: row['sport_type'] as String? ??
          row['sport'] as String? ??
          '',
      courtType: CourtType.fromString(row['court_type'] as String? ?? ''),
      // Support both `price_per_hour` (schema) and `hourly_price` (legacy).
      pricePerHour: (row['price_per_hour'] as num?)?.toDouble() ??
          (row['hourly_price'] as num?)?.toDouble() ??
          0.0,
      isAvailable: row['is_available'] as bool? ?? true,
    );
  }
}
