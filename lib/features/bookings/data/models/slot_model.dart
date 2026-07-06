import '../../domain/entities/slot.dart';
import '../../domain/entities/slot_status.dart';

/// Data model extending [Slot] with JSON serialisation for Supabase rows.
///
/// Schema: slots(id, court_id, start_datetime, end_datetime, status, created_at)
class SlotModel extends Slot {
  const SlotModel({
    required super.id,
    required super.courtId,
    required super.startDatetime,
    required super.endDatetime,
    required super.status,
  });

  factory SlotModel.fromJson(Map<String, dynamic> json) {
    return SlotModel(
      id: json['id'] as String,
      courtId: json['court_id'] as String,
      startDatetime: DateTime.parse(json['start_datetime'] as String).toLocal(),
      endDatetime: DateTime.parse(json['end_datetime'] as String).toLocal(),
      status: SlotStatus.fromString(json['status'] as String?),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'court_id': courtId,
      'start_datetime': startDatetime.toUtc().toIso8601String(),
      'end_datetime': endDatetime.toUtc().toIso8601String(),
      'status': status.dbValue,
    };
  }
}
