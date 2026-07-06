import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/venue.dart';
import '../repositories/venue_repository.dart';

/// Use case for fetching a single venue by ID.
class GetVenueDetailUseCase {
  final VenueRepository _repository;

  const GetVenueDetailUseCase(this._repository);

  Future<Either<Failure, Venue>> call({required String id}) {
    return _repository.getVenueById(id: id);
  }
}
