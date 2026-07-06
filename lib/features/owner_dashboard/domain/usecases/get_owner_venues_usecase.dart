import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../venues/domain/entities/venue.dart';
import '../repositories/owner_repository.dart';

/// Returns all venues owned by the current authenticated user.
class GetOwnerVenuesUseCase {
  final OwnerRepository _repo;
  const GetOwnerVenuesUseCase(this._repo);

  Future<Either<Failure, List<Venue>>> call() => _repo.getOwnerVenues();
}
