import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../data/datasources/booking_remote_datasource.dart';
import '../../data/repositories/booking_repository_impl.dart';
import '../../domain/entities/booking.dart';
import '../../domain/entities/slot.dart';
import '../../domain/repositories/booking_repository.dart';
import '../../domain/usecases/cancel_booking_usecase.dart';
import '../../domain/usecases/create_booking_usecase.dart';
import '../../domain/usecases/get_booking_by_id_usecase.dart';
import '../../domain/usecases/get_bookings_by_user_usecase.dart';
import '../../domain/usecases/get_slots_by_court_usecase.dart';

// ── Data layer ─────────────────────────────────────────────────────────────────

final bookingRemoteDataSourceProvider =
    Provider<BookingRemoteDataSource>((ref) {
  return BookingRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepositoryImpl(ref.watch(bookingRemoteDataSourceProvider));
});

// ── Use-case providers ─────────────────────────────────────────────────────────

final getSlotsByCourtUseCaseProvider =
    Provider<GetSlotsByCourtUseCase>((ref) {
  return GetSlotsByCourtUseCase(ref.watch(bookingRepositoryProvider));
});

final getBookingsByUserUseCaseProvider =
    Provider<GetBookingsByUserUseCase>((ref) {
  return GetBookingsByUserUseCase(ref.watch(bookingRepositoryProvider));
});

final getBookingByIdUseCaseProvider =
    Provider<GetBookingByIdUseCase>((ref) {
  return GetBookingByIdUseCase(ref.watch(bookingRepositoryProvider));
});

final createBookingUseCaseProvider = Provider<CreateBookingUseCase>((ref) {
  return CreateBookingUseCase(ref.watch(bookingRepositoryProvider));
});

final cancelBookingUseCaseProvider = Provider<CancelBookingUseCase>((ref) {
  return CancelBookingUseCase(ref.watch(bookingRepositoryProvider));
});

// ── Slots state (family by courtId) ───────────────────────────────────────────

/// Lazily loads and caches all slots for a given [courtId].
final slotsProvider =
    FutureProvider.family<List<Slot>, String>((ref, courtId) async {
  final result = await ref
      .watch(getSlotsByCourtUseCaseProvider)
      .call(courtId: courtId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (slots) => slots,
  );
});

// ── Booking history state ──────────────────────────────────────────────────────

/// Reactive list of all bookings for the authenticated user.
class BookingHistoryNotifier extends AsyncNotifier<List<Booking>> {
  @override
  Future<List<Booking>> build() async => [];

  Future<void> load({required String userId}) async {
    state = const AsyncLoading();
    final result = await ref
        .read(getBookingsByUserUseCaseProvider)
        .call(userId: userId);
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (bookings) => AsyncData(bookings),
    );
  }
}

final bookingHistoryNotifierProvider =
    AsyncNotifierProvider<BookingHistoryNotifier, List<Booking>>(
        BookingHistoryNotifier.new);

// ── Booking controller ─────────────────────────────────────────────────────────

/// Handles create and cancel mutations.
///
/// State type is `void`; callers inspect the `bool` return value.
/// The [bookingHistoryNotifierProvider] is refreshed after each mutation.
class BookingController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Creates a booking for [slotId] and refreshes the history.
  ///
  /// Returns the created [Booking] on success, or `null` on failure.
  Future<Booking?> book({
    required String userId,
    required String slotId,
    required double totalAmount,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(createBookingUseCaseProvider).call(
          userId: userId,
          slotId: slotId,
          totalAmount: totalAmount,
        );

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return null;
      },
      (booking) {
        state = const AsyncData(null);
        // Refresh history so the new booking appears immediately.
        ref
            .read(bookingHistoryNotifierProvider.notifier)
            .load(userId: userId);
        return booking;
      },
    );
  }

  /// Cancels the booking identified by [bookingId] and refreshes history.
  Future<bool> cancel({
    required String bookingId,
    required String userId,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(cancelBookingUseCaseProvider)
        .call(bookingId: bookingId);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        ref
            .read(bookingHistoryNotifierProvider.notifier)
            .load(userId: userId);
        return true;
      },
    );
  }
}

final bookingControllerProvider =
    AsyncNotifierProvider<BookingController, void>(BookingController.new);
