import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/court.dart';
import '../entities/venue.dart';
import '../entities/venue_facility.dart';

/// Abstract repository interface for venue data operations.
abstract class VenueRepository {
  /// Returns a list of active venues, optionally filtered by [city].
  Future<Either<Failure, List<Venue>>> getVenues({String? city});

  /// Returns a single venue by its [id].
  Future<Either<Failure, Venue>> getVenueById({required String id});

  /// Returns all facilities for [venueId].
  Future<Either<Failure, List<VenueFacility>>> getFacilities({
    required String venueId,
  });

  /// Returns all courts for [venueId].
  Future<Either<Failure, List<Court>>> getCourts({required String venueId});
}
