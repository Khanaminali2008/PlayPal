import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/booking.dart';
import '../entities/slot.dart';

/// Abstract repository interface for booking-related data operations.
abstract class BookingRepository {
  /// Returns all available slots for the given [courtId].
  Future<Either<Failure, List<Slot>>> getSlotsByCourt({
    required String courtId,
  });

  /// Returns all bookings belonging to [userId], ordered newest-first.
  Future<Either<Failure, List<Booking>>> getBookingsByUser({
    required String userId,
  });

  /// Returns a single booking by [bookingId].
  Future<Either<Failure, Booking>> getBookingById({
    required String bookingId,
  });

  /// Creates a new booking for [slotId] by [userId] and marks the slot
  /// as 'booked'.
  Future<Either<Failure, Booking>> createBooking({
    required String userId,
    required String slotId,
    required double totalAmount,
  });

  /// Cancels an existing booking and resets the slot status to 'available'.
  Future<Either<Failure, Booking>> cancelBooking({
    required String bookingId,
  });
}
