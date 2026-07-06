import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

/// Creates a booking for a slot, marking the slot as 'booked'.
class CreateBookingUseCase {
  final BookingRepository _repository;
  const CreateBookingUseCase(this._repository);

  Future<Either<Failure, Booking>> call({
    required String userId,
    required String slotId,
    required double totalAmount,
  }) {
    return _repository.createBooking(
      userId: userId,
      slotId: slotId,
      totalAmount: totalAmount,
    );
  }
}
