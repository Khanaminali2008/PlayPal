import '../../domain/entities/team.dart';

/// Data model extending [Team] with JSON serialisation for Supabase rows.
///
/// Schema: teams(id, created_by, name, sport, description, city,
///               max_members, is_open, created_at)
///
/// The datasource joins `team_members` so [currentMemberCount] is
/// resolved from the nested list of active member rows.
class TeamModel extends Team {
  const TeamModel({
    required super.id,
    required super.createdBy,
    required super.name,
    required super.sport,
    super.description,
    super.city,
    required super.maxMembers,
    required super.isOpen,
    super.createdAt,
    super.currentMemberCount,
  });

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    // Column compatibility:
    //   Pre-migration: captain_id (no sport/description/city/max_members/is_open)
    //   Post-migration: created_by + all extra columns
    return TeamModel(
      id: json['id'] as String,
      createdBy: (json['created_by'] ?? json['captain_id']) as String? ?? '',
      name: json['name'] as String,
      sport: json['sport'] as String? ?? 'Other',
      description: json['description'] as String?,
      city: json['city'] as String?,
      maxMembers: json['max_members'] as int? ?? 15,
      isOpen: json['is_open'] as bool? ?? true,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String).toLocal()
          : null,
      currentMemberCount: _resolveCount(json),
    );
  }

  /// Resolves active member count from the JSON response.
  ///
  /// Supports:
  ///   • `member_count` int column (computed/aliased)
  ///   • `team_members` List (joined rows, filters active only)
  static int _resolveCount(Map<String, dynamic> json) {
    final raw = json['member_count'];
    if (raw is int) return raw;

    final members = json['team_members'];
    if (members is List) return members.length;
    return 0;
  }

  /// Minimal payload for inserting a new team row.
  /// NOTE: Only includes columns present in the current DB schema.
  /// After migration, add sport, description, city, max_members, is_open.
  Map<String, dynamic> toInsertJson() {
    return {
      'captain_id': createdBy, // renamed to created_by by migration
      'name': name,
    };
  }
}
