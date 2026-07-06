import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/booking.dart';
import '../repositories/booking_repository.dart';

/// Returns the full booking history for the authenticated user.
class GetBookingsByUserUseCase {
  final BookingRepository _repository;
  const GetBookingsByUserUseCase(this._repository);

  Future<Either<Failure, List<Booking>>> call({required String userId}) {
    return _repository.getBookingsByUser(userId: userId);
  }
}
