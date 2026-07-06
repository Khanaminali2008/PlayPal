import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../venues/domain/entities/court.dart';
import '../../../venues/domain/entities/venue.dart';

/// Repository interface for owner-scoped operations.
///
/// Queries are always scoped to the authenticated owner — the datasource
/// passes `auth.uid()` via Supabase RLS, so no explicit [ownerId] param
/// is needed on reads. It is still required for insert/update to satisfy
/// the RLS `WITH CHECK` clause.
abstract class OwnerRepository {
  /// Returns all venues owned by the current user.
  Future<Either<Failure, List<Venue>>> getOwnerVenues();

  /// Returns all courts for a specific [venueId].
  Future<Either<Failure, List<Court>>> getVenueCourts({
    required String venueId,
  });

  /// Returns all bookings for courts in [venueId], most recent first.
  Future<Either<Failure, List<Booking>>> getVenueBookings({
    required String venueId,
  });

  /// Toggles `courts.is_available` for [courtId].
  Future<Either<Failure, Court>> toggleCourtAvailability({
    required String courtId,
    required bool isAvailable,
  });

  /// Sets `venues.is_active` to [isActive] for [venueId].
  Future<Either<Failure, Venue>> updateVenueStatus({
    required String venueId,
    required bool isActive,
  });
}
