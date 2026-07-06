import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

/// Returns a single booking by ID.
class GetBookingByIdUseCase {
  final BookingRepository _repository;
  const GetBookingByIdUseCase(this._repository);

  Future<Either<Failure, Booking>> call({required String bookingId}) {
    return _repository.getBookingById(bookingId: bookingId);
  }
}
