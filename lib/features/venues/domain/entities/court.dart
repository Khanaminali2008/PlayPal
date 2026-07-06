import 'court_type.dart';

/// Pure Dart business object representing a sports court within a venue.
class Court {
  final String id;
  final String venueId;
  final String name;
  final String sportType;
  final CourtType courtType;
  final double pricePerHour;
  final bool isAvailable;

  const Court({
    required this.id,
    required this.venueId,
    required this.name,
    required this.sportType,
    required this.courtType,
    required this.pricePerHour,
    required this.isAvailable,
  });

  Court copyWith({
    String? id,
    String? venueId,
    String? name,
    String? sportType,
    CourtType? courtType,
    double? pricePerHour,
    bool? isAvailable,
  }) {
    return Court(
      id: id ?? this.id,
      venueId: venueId ?? this.venueId,
      name: name ?? this.name,
      sportType: sportType ?? this.sportType,
      courtType: courtType ?? this.courtType,
      pricePerHour: pricePerHour ?? this.pricePerHour,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Court && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Court(id: $id, venueId: $venueId, name: $name, sportType: $sportType)';
}
