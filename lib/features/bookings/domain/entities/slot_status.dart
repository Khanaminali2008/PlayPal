/// Represents the booking status of a court slot.
///
/// Matches the raw text values stored in the `slots.status` column.
enum SlotStatus {
  available,
  booked,
  blocked;

  static SlotStatus fromString(String? value) {
    return SlotStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SlotStatus.available,
    );
  }

  String get dbValue => name;

  String get label {
    switch (this) {
      case SlotStatus.available:
        return 'Available';
      case SlotStatus.booked:
        return 'Booked';
      case SlotStatus.blocked:
        return 'Blocked';
    }
  }

  bool get isBookable => this == SlotStatus.available;
}
