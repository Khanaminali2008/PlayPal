import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/errors/failures.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/slot.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_datasource.dart';

/// Concrete implementation of [BookingRepository] with Supabase error mapping.
class BookingRepositoryImpl implements BookingRepository {
  final BookingRemoteDataSource _remoteDataSource;

  BookingRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<Slot>>> getSlotsByCourt({
    required String courtId,
  }) async {
    try {
      final models = await _remoteDataSource.getSlotsByCourt(courtId: courtId);
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Booking>>> getBookingsByUser({
    required String userId,
  }) async {
    try {
      final models =
          await _remoteDataSource.getBookingsByUser(userId: userId);
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Booking>> getBookingById({
    required String bookingId,
  }) async {
    try {
      final model =
          await _remoteDataSource.getBookingById(bookingId: bookingId);
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Booking>> createBooking({
    required String userId,
    required String slotId,
    required double totalAmount,
  }) async {
    try {
      final model = await _remoteDataSource.createBooking(
        userId: userId,
        slotId: slotId,
        totalAmount: totalAmount,
      );
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Booking>> cancelBooking({
    required String bookingId,
  }) async {
    try {
      final model =
          await _remoteDataSource.cancelBooking(bookingId: bookingId);
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
