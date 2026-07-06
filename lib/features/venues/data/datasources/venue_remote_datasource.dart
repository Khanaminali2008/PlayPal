import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/court_model.dart';
import '../models/venue_facility_model.dart';
import '../models/venue_model.dart';

/// Abstract remote data source for venue queries.
abstract class VenueRemoteDataSource {
  /// Fetches venues. If [city] is provided, filters with ILIKE.
  Future<List<VenueModel>> getVenues({String? city});

  /// Fetches a single venue by [id].
  Future<VenueModel> getVenueById({required String id});

  /// Fetches all facilities for [venueId].
  Future<List<VenueFacilityModel>> getFacilities({required String venueId});

  /// Fetches all courts for [venueId].
  Future<List<CourtModel>> getCourts({required String venueId});
}

/// Supabase implementation of [VenueRemoteDataSource].
class VenueRemoteDataSourceImpl implements VenueRemoteDataSource {
  final SupabaseClient _client;

  VenueRemoteDataSourceImpl(this._client);

  // ── venues ────────────────────────────────────────────────────────────────

  @override
  Future<List<VenueModel>> getVenues({String? city}) async {
    // NOTE: 'is_active' and 'rating' columns do not exist in the current schema.
    // Fetching all venues ordered by name until those columns are added.

    final List<dynamic> data;

    if (city != null && city.trim().isNotEmpty) {
      data = await _client
          .from('venues')
          .select()
          .ilike('city', '%${city.trim()}%')
          .order('name', ascending: true);
    } else {
      data = await _client
          .from('venues')
          .select()
          .order('name', ascending: true);
    }

    // ── DEBUG PRINT ──────────────────────────────────────────────────────────
    // Temporary debug: print raw Supabase response before model conversion.
    // ignore: avoid_print
    print('[VenueRemoteDataSource] fetchVenuesByCity raw response: $data');
    // ────────────────────────────────────────────────────────────────────────

    return data
        .map((row) => VenueModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<VenueModel> getVenueById({required String id}) async {
    final data = await _client.from('venues').select().eq('id', id).single();
    return VenueModel.fromJson(data);
  }

  // ── venue_facilities ───────────────────────────────────────────────────────

  @override
  Future<List<VenueFacilityModel>> getFacilities({
    required String venueId,
  }) async {
    // NOTE: 'name' column does not exist in venue_facilities. Ordering removed.
    final data = await _client
        .from('venue_facilities')
        .select()
        .eq('venue_id', venueId);

    return data
        .map((row) => VenueFacilityModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  // ── courts ─────────────────────────────────────────────────────────────────

  @override
  Future<List<CourtModel>> getCourts({required String venueId}) async {
    final data = await _client
        .from('courts')
        .select()
        .eq('venue_id', venueId)
        .order('name', ascending: true);

    return data
        .map((row) => CourtModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }
}
