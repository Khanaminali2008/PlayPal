import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../venues/domain/entities/venue.dart';
import '../repositories/owner_repository.dart';

/// Sets `venues.is_active` for [venueId].
class UpdateVenueStatusUseCase {
  final OwnerRepository _repo;
  const UpdateVenueStatusUseCase(this._repo);

  Future<Either<Failure, Venue>> call({
    required String venueId,
    required bool isActive,
  }) =>
      _repo.updateVenueStatus(venueId: venueId, isActive: isActive);
}
