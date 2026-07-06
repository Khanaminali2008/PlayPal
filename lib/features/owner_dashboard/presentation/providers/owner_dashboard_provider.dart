import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../venues/domain/entities/court.dart';
import '../../../venues/domain/entities/venue.dart';
import '../../data/datasources/owner_remote_datasource.dart';
import '../../data/repositories/owner_repository_impl.dart';
import '../../domain/repositories/owner_repository.dart';
import '../../domain/usecases/get_owner_venues_usecase.dart';
import '../../domain/usecases/get_venue_bookings_usecase.dart';
import '../../domain/usecases/toggle_court_availability_usecase.dart';
import '../../domain/usecases/update_venue_status_usecase.dart';

// ── Data layer ───────────────────────────────────────────────────────────────

final ownerRemoteDataSourceProvider =
    Provider<OwnerRemoteDataSource>((ref) {
  return OwnerRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

final ownerRepositoryProvider = Provider<OwnerRepository>((ref) {
  return OwnerRepositoryImpl(ref.watch(ownerRemoteDataSourceProvider));
});

// ── Use-case providers ───────────────────────────────────────────────────────

final getOwnerVenuesUseCaseProvider =
    Provider<GetOwnerVenuesUseCase>((ref) {
  return GetOwnerVenuesUseCase(ref.watch(ownerRepositoryProvider));
});

final getVenueBookingsUseCaseProvider =
    Provider<GetVenueBookingsUseCase>((ref) {
  return GetVenueBookingsUseCase(ref.watch(ownerRepositoryProvider));
});

final toggleCourtAvailabilityUseCaseProvider =
    Provider<ToggleCourtAvailabilityUseCase>((ref) {
  return ToggleCourtAvailabilityUseCase(ref.watch(ownerRepositoryProvider));
});

final updateVenueStatusUseCaseProvider =
    Provider<UpdateVenueStatusUseCase>((ref) {
  return UpdateVenueStatusUseCase(ref.watch(ownerRepositoryProvider));
});

// ── Query providers ──────────────────────────────────────────────────────────

/// All venues owned by the current user.
final ownerVenuesProvider = FutureProvider<List<Venue>>((ref) async {
  final result =
      await ref.watch(getOwnerVenuesUseCaseProvider).call();
  return result.fold(
    (f) => throw Exception(f.message),
    (v) => v,
  );
});

/// All bookings for a specific venue, keyed by [venueId].
final venueBookingsProvider =
    FutureProvider.family<List<Booking>, String>((ref, venueId) async {
  final result = await ref
      .watch(getVenueBookingsUseCaseProvider)
      .call(venueId: venueId);
  return result.fold(
    (f) => throw Exception(f.message),
    (b) => b,
  );
});

// ── Mutation controller ──────────────────────────────────────────────────────

/// Handles court toggle and venue status mutations.
class OwnerController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Toggles [courtId]'s availability and refreshes affected providers.
  Future<Court?> toggleCourt({
    required String courtId,
    required bool isAvailable,
    required String venueId,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(toggleCourtAvailabilityUseCaseProvider)
        .call(courtId: courtId, isAvailable: isAvailable);

    return result.fold(
      (f) {
        state = AsyncError(f.message, StackTrace.current);
        return null;
      },
      (court) {
        state = const AsyncData(null);
        // Refresh the courts list for this venue via the existing venue provider.
        ref.invalidate(ownerVenuesProvider);
        return court;
      },
    );
  }

  /// Sets `venues.is_active` for [venueId] and refreshes the venue list.
  Future<Venue?> setVenueStatus({
    required String venueId,
    required bool isActive,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(updateVenueStatusUseCaseProvider)
        .call(venueId: venueId, isActive: isActive);

    return result.fold(
      (f) {
        state = AsyncError(f.message, StackTrace.current);
        return null;
      },
      (venue) {
        state = const AsyncData(null);
        ref.invalidate(ownerVenuesProvider);
        return venue;
      },
    );
  }
}

final ownerControllerProvider =
    AsyncNotifierProvider<OwnerController, void>(OwnerController.new);
