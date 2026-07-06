import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../data/datasources/venue_remote_datasource.dart';
import '../../data/repositories/venue_repository_impl.dart';
import '../../domain/entities/court.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_facility.dart';
import '../../domain/repositories/venue_repository.dart';
import '../../domain/usecases/get_venue_courts_usecase.dart';
import '../../domain/usecases/get_venue_detail_usecase.dart';
import '../../domain/usecases/get_venue_facilities_usecase.dart';
import '../../domain/usecases/get_venues_usecase.dart';

// ── Data layer ─────────────────────────────────────────────────────────────────

final venueRemoteDataSourceProvider = Provider<VenueRemoteDataSource>((ref) {
  return VenueRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

final venueRepositoryProvider = Provider<VenueRepository>((ref) {
  return VenueRepositoryImpl(ref.watch(venueRemoteDataSourceProvider));
});

// ── Use-case providers ──────────────────────────────────────────────────────

final getVenuesUseCaseProvider = Provider<GetVenuesUseCase>((ref) {
  return GetVenuesUseCase(ref.watch(venueRepositoryProvider));
});

final getVenueDetailUseCaseProvider = Provider<GetVenueDetailUseCase>((ref) {
  return GetVenueDetailUseCase(ref.watch(venueRepositoryProvider));
});

final getVenueFacilitiesUseCaseProvider =
    Provider<GetVenueFacilitiesUseCase>((ref) {
  return GetVenueFacilitiesUseCase(ref.watch(venueRepositoryProvider));
});

final getVenueCourtsUseCaseProvider = Provider<GetVenueCourtsUseCase>((ref) {
  return GetVenueCourtsUseCase(ref.watch(venueRepositoryProvider));
});

// ── Venues list state ──────────────────────────────────────────────────────

/// Reactive list of venues; supports optional city filtering.
///
/// Call [loadVenues] from [VenuesScreen.initState] and whenever the search
/// query changes (debounced in the UI layer).
class VenuesNotifier extends AsyncNotifier<List<Venue>> {
  @override
  Future<List<Venue>> build() async => [];

  Future<void> loadVenues({String? city}) async {
    state = const AsyncLoading();
    final result = await ref.read(getVenuesUseCaseProvider).call(city: city);
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (venues) => AsyncData(venues),
    );
  }
}

final venuesNotifierProvider =
    AsyncNotifierProvider<VenuesNotifier, List<Venue>>(VenuesNotifier.new);

// ── Venue detail (family) ──────────────────────────────────────────────────

/// Lazily loads a single [Venue] identified by [venueId].
final venueDetailProvider =
    FutureProvider.family<Venue, String>((ref, venueId) async {
  final result = await ref
      .watch(getVenueDetailUseCaseProvider)
      .call(id: venueId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (venue) => venue,
  );
});

// ── Venue facilities (family) ──────────────────────────────────────────────

/// Lazily loads the [VenueFacility] list for [venueId].
final venueFacilitiesProvider =
    FutureProvider.family<List<VenueFacility>, String>((ref, venueId) async {
  final result = await ref
      .watch(getVenueFacilitiesUseCaseProvider)
      .call(venueId: venueId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (facilities) => facilities,
  );
});

// ── Venue courts (family) ──────────────────────────────────────────────────

/// Lazily loads the [Court] list for [venueId].
final venueCourtsProvider =
    FutureProvider.family<List<Court>, String>((ref, venueId) async {
  final result = await ref
      .watch(getVenueCourtsUseCaseProvider)
      .call(venueId: venueId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (courts) => courts,
  );
});
