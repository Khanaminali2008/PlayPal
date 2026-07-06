import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

/// Cancels an existing booking and resets the slot to 'available'.
class CancelBookingUseCase {
  final BookingRepository _repository;
  const CancelBookingUseCase(this._repository);

  Future<Either<Failure, Booking>> call({required String bookingId}) {
    return _repository.cancelBooking(bookingId: bookingId);
  }
}
