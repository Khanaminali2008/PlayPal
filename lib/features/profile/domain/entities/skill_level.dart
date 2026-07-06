/// Represents the skill level of a user for a particular sport.
enum SkillLevel {
  beginner,
  intermediate,
  advanced,
  expert;

  /// Converts a raw Supabase string value to [SkillLevel].
  static SkillLevel fromString(String value) {
    return SkillLevel.values.firstWhere(
      (e) => e.name == value,
      orElse: () => SkillLevel.beginner,
    );
  }

  /// Returns the database-compatible string representation.
  String get dbValue => name;

  /// Returns a user-friendly display label.
  String get label {
    switch (this) {
      case SkillLevel.beginner:
        return 'Beginner';
      case SkillLevel.intermediate:
        return 'Intermediate';
      case SkillLevel.advanced:
        return 'Advanced';
      case SkillLevel.expert:
        return 'Expert';
    }
  }
}
