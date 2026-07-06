import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/slot.dart';
import '../repositories/booking_repository.dart';

/// Returns all slots for a given court — available, booked, and blocked.
class GetSlotsByCourtUseCase {
  final BookingRepository _repository;
  const GetSlotsByCourtUseCase(this._repository);

  Future<Either<Failure, List<Slot>>> call({required String courtId}) {
    return _repository.getSlotsByCourt(courtId: courtId);
  }
}
