import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/errors/failures.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../venues/domain/entities/court.dart';
import '../../../venues/domain/entities/venue.dart';
import '../../domain/repositories/owner_repository.dart';
import '../datasources/owner_remote_datasource.dart';

/// Concrete [OwnerRepository] that delegates to [OwnerRemoteDataSource]
/// and maps [supabase.PostgrestException] to [ServerFailure].
class OwnerRepositoryImpl implements OwnerRepository {
  final OwnerRemoteDataSource _ds;
  OwnerRepositoryImpl(this._ds);

  @override
  Future<Either<Failure, List<Venue>>> getOwnerVenues() async {
    try {
      return Right(await _ds.getOwnerVenues());
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Court>>> getVenueCourts({
    required String venueId,
  }) async {
    try {
      return Right(await _ds.getVenueCourts(venueId: venueId));
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Booking>>> getVenueBookings({
    required String venueId,
  }) async {
    try {
      return Right(await _ds.getVenueBookings(venueId: venueId));
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Court>> toggleCourtAvailability({
    required String courtId,
    required bool isAvailable,
  }) async {
    try {
      return Right(await _ds.toggleCourtAvailability(
          courtId: courtId, isAvailable: isAvailable));
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Venue>> updateVenueStatus({
    required String venueId,
    required bool isActive,
  }) async {
    try {
      return Right(await _ds.updateVenueStatus(
          venueId: venueId, isActive: isActive));
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
