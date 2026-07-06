/// Pure Dart business object representing a venue facility (e.g. Parking).
class VenueFacility {
  final String id;
  final String venueId;
  final String name;
  final String iconName;

  const VenueFacility({
    required this.id,
    required this.venueId,
    required this.name,
    required this.iconName,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VenueFacility &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'VenueFacility(id: $id, venueId: $venueId, name: $name)';
}
