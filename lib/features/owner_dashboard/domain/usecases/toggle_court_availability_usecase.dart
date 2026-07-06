import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../venues/domain/entities/court.dart';
import '../repositories/owner_repository.dart';

/// Toggles `courts.is_available` for [courtId].
class ToggleCourtAvailabilityUseCase {
  final OwnerRepository _repo;
  const ToggleCourtAvailabilityUseCase(this._repo);

  Future<Either<Failure, Court>> call({
    required String courtId,
    required bool isAvailable,
  }) =>
      _repo.toggleCourtAvailability(
          courtId: courtId, isAvailable: isAvailable);
}
