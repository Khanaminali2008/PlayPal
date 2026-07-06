import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../repositories/owner_repository.dart';

/// Returns all bookings for courts inside [venueId].
class GetVenueBookingsUseCase {
  final OwnerRepository _repo;
  const GetVenueBookingsUseCase(this._repo);

  Future<Either<Failure, List<Booking>>> call({required String venueId}) =>
      _repo.getVenueBookings(venueId: venueId);
}
