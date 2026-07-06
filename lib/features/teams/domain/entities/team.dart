/// Pure Dart domain entity representing a sports team.
///
/// Maps to the `teams` table:
/// teams(id, created_by, name, sport, description, city,
///        max_members, is_open, created_at)
class Team {
  final String id;
  final String createdBy;
  final String name;
  final String sport;
  final String? description;
  final String? city;
  final int maxMembers;
  final bool isOpen;
  final DateTime? createdAt;

  /// Denormalised active member count hydrated from a join.
  final int currentMemberCount;

  const Team({
    required this.id,
    required this.createdBy,
    required this.name,
    required this.sport,
    this.description,
    this.city,
    required this.maxMembers,
    required this.isOpen,
    this.createdAt,
    this.currentMemberCount = 0,
  });

  /// Whether there is still at least one spot available.
  bool get hasAvailableSpot => currentMemberCount < maxMembers;

  /// Remaining member slots.
  int get availableSpots => maxMembers - currentMemberCount;

  Team copyWith({
    String? id,
    String? createdBy,
    String? name,
    String? sport,
    String? description,
    String? city,
    int? maxMembers,
    bool? isOpen,
    DateTime? createdAt,
    int? currentMemberCount,
  }) {
    return Team(
      id: id ?? this.id,
      createdBy: createdBy ?? this.createdBy,
      name: name ?? this.name,
      sport: sport ?? this.sport,
      description: description ?? this.description,
      city: city ?? this.city,
      maxMembers: maxMembers ?? this.maxMembers,
      isOpen: isOpen ?? this.isOpen,
      createdAt: createdAt ?? this.createdAt,
      currentMemberCount: currentMemberCount ?? this.currentMemberCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Team && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'Team(id: $id, name: $name, sport: $sport, isOpen: $isOpen)';
}
