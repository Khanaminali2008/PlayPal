import 'skill_level.dart';

/// Pure Dart business object representing a sport associated with a user.
class UserSport {
  final String id;
  final String userId;
  final String sportName;
  final SkillLevel skillLevel;

  const UserSport({
    required this.id,
    required this.userId,
    required this.sportName,
    required this.skillLevel,
  });

  UserSport copyWith({
    String? id,
    String? userId,
    String? sportName,
    SkillLevel? skillLevel,
  }) {
    return UserSport(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sportName: sportName ?? this.sportName,
      skillLevel: skillLevel ?? this.skillLevel,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSport &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          sportName == other.sportName &&
          skillLevel == other.skillLevel;

  @override
  int get hashCode =>
      id.hashCode ^ userId.hashCode ^ sportName.hashCode ^ skillLevel.hashCode;

  @override
  String toString() =>
      'UserSport(id: $id, userId: $userId, sportName: $sportName, skillLevel: $skillLevel)';
}
