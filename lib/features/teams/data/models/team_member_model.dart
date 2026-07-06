import '../../domain/entities/team_member.dart';
import '../../domain/entities/team_member_role.dart';
import '../../domain/entities/team_member_status.dart';

/// Data model extending [TeamMember] with JSON serialisation for Supabase rows.
///
/// Schema: team_members(id, team_id, user_id, role, created_at)
///
/// NOTE: There is no 'status' column in team_members. Membership is determined
/// by row existence — leaving deletes the row. The [status] field is defaulted
/// to [TeamMemberStatus.active] for all hydrated members.
///
/// The datasource joins `users(full_name)` to hydrate [displayName].
class TeamMemberModel extends TeamMember {
  const TeamMemberModel({
    required super.id,
    required super.teamId,
    required super.userId,
    required super.role,
    required super.status,
    required super.joinedAt,
    super.displayName,
  });

  factory TeamMemberModel.fromJson(Map<String, dynamic> json) {
    // Nested profile row — datasource joins profiles(full_name).
    final profileJson = json['profiles'] as Map<String, dynamic>?;

    return TeamMemberModel(
      id: json['id'] as String,
      teamId: json['team_id'] as String,
      userId: json['user_id'] as String,
      role: TeamMemberRole.fromString(json['role'] as String?),
      // No status column — all rows represent active members.
      status: TeamMemberStatus.active,
      // created_at used as joinedAt.
      joinedAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String).toLocal()
          : DateTime.now(),
      displayName: profileJson?['full_name'] as String?,
    );
  }

  /// Payload for inserting a new member row (join a team).
  /// No status column in the schema.
  Map<String, dynamic> toInsertJson() {
    return {
      'team_id': teamId,
      'user_id': userId,
      'role': role.dbValue,
    };
  }
}
