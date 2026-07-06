import '../../domain/entities/skill_level.dart';
import '../../domain/entities/user_sport.dart';

/// Data model that extends [UserSport] with JSON serialisation for Supabase.
class UserSportModel extends UserSport {
  const UserSportModel({
    required super.id,
    required super.userId,
    required super.sportName,
    required super.skillLevel,
  });

  /// Creates a [UserSportModel] from a Supabase row map.
  factory UserSportModel.fromJson(Map<String, dynamic> json) {
    return UserSportModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      sportName: json['sport_name'] as String,
      skillLevel: SkillLevel.fromString(json['skill_level'] as String),
    );
  }

  /// Serialises to a map for Supabase insert / update.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'sport_name': sportName,
      'skill_level': skillLevel.dbValue,
    };
  }

  /// Serialises to a map for Supabase insert (no id field).
  Map<String, dynamic> toInsertJson() {
    return {
      'user_id': userId,
      'sport_name': sportName,
      'skill_level': skillLevel.dbValue,
    };
  }

  /// Converts a domain [UserSport] entity to a [UserSportModel].
  factory UserSportModel.fromEntity(UserSport sport) {
    return UserSportModel(
      id: sport.id,
      userId: sport.userId,
      sportName: sport.sportName,
      skillLevel: sport.skillLevel,
    );
  }
}
