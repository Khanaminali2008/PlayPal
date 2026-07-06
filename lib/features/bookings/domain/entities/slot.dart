import 'slot_status.dart';

/// Pure Dart domain entity representing a bookable time slot for a court.
///
/// Maps to the `slots` table:
/// slots(id, court_id, start_datetime, end_datetime, status, created_at)
class Slot {
  final String id;
  final String courtId;
  final DateTime startDatetime;
  final DateTime endDatetime;
  final SlotStatus status;

  const Slot({
    required this.id,
    required this.courtId,
    required this.startDatetime,
    required this.endDatetime,
    required this.status,
  });

  /// Duration of the slot.
  Duration get duration => endDatetime.difference(startDatetime);

  /// Returns true if this slot can be booked.
  bool get isBookable => status.isBookable;

  Slot copyWith({
    String? id,
    String? courtId,
    DateTime? startDatetime,
    DateTime? endDatetime,
    SlotStatus? status,
  }) {
    return Slot(
      id: id ?? this.id,
      courtId: courtId ?? this.courtId,
      startDatetime: startDatetime ?? this.startDatetime,
      endDatetime: endDatetime ?? this.endDatetime,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Slot && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Slot(id: $id, courtId: $courtId, status: ${status.name}, '
      'start: $startDatetime, end: $endDatetime)';
}
