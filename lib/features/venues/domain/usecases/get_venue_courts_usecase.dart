import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/court.dart';
import '../repositories/venue_repository.dart';

/// Use case for fetching all courts of a given venue.
class GetVenueCourtsUseCase {
  final VenueRepository _repository;

  const GetVenueCourtsUseCase(this._repository);

  Future<Either<Failure, List<Court>>> call({required String venueId}) {
    return _repository.getCourts(venueId: venueId);
  }
}
