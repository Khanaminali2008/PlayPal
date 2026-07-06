import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/venue_facility.dart';
import '../repositories/venue_repository.dart';

/// Use case for fetching all facilities of a given venue.
class GetVenueFacilitiesUseCase {
  final VenueRepository _repository;

  const GetVenueFacilitiesUseCase(this._repository);

  Future<Either<Failure, List<VenueFacility>>> call({
    required String venueId,
  }) {
    return _repository.getFacilities(venueId: venueId);
  }
}
