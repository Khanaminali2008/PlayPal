/// Represents the payment/booking status of a booking record.
///
/// Matches the raw text values stored in the `bookings.booking_status` column.
enum BookingStatus {
  pending,
  confirmed,
  cancelled,
  completed;

  static BookingStatus fromString(String? value) {
    return BookingStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => BookingStatus.pending,
    );
  }

  String get dbValue => name;

  String get label {
    switch (this) {
      case BookingStatus.pending:
        return 'Pending';
      case BookingStatus.confirmed:
        return 'Confirmed';
      case BookingStatus.cancelled:
        return 'Cancelled';
      case BookingStatus.completed:
        return 'Completed';
    }
  }

  bool get isCancellable =>
      this == BookingStatus.pending || this == BookingStatus.confirmed;
}
