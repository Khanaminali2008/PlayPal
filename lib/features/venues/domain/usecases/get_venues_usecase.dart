import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/venue.dart';
import '../repositories/venue_repository.dart';

/// Use case for fetching the venues list, with optional city filter.
class GetVenuesUseCase {
  final VenueRepository _repository;

  const GetVenuesUseCase(this._repository);

  Future<Either<Failure, List<Venue>>> call({String? city}) {
    return _repository.getVenues(city: city);
  }
}
