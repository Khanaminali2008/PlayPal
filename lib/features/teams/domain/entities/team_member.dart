import 'team_member_role.dart';
import 'team_member_status.dart';

/// Pure Dart domain entity representing a player's membership in a [Team].
///
/// Maps to the `team_members` table:
/// team_members(id, team_id, user_id, role, status, joined_at)
///
/// [displayName] is denormalised from a join on `profiles.full_name`.
class TeamMember {
  final String id;
  final String teamId;
  final String userId;
  final TeamMemberRole role;
  final TeamMemberStatus status;
  final DateTime joinedAt;

  /// Denormalised from `profiles(full_name)` — may be null if profile absent.
  final String? displayName;

  const TeamMember({
    required this.id,
    required this.teamId,
    required this.userId,
    required this.role,
    required this.status,
    required this.joinedAt,
    this.displayName,
  });

  /// Initials derived from [displayName] for avatar rendering.
  String get initials {
    if (displayName == null || displayName!.trim().isEmpty) return '?';
    final parts = displayName!.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  TeamMember copyWith({
    String? id,
    String? teamId,
    String? userId,
    TeamMemberRole? role,
    TeamMemberStatus? status,
    DateTime? joinedAt,
    String? displayName,
  }) {
    return TeamMember(
      id: id ?? this.id,
      teamId: teamId ?? this.teamId,
      userId: userId ?? this.userId,
      role: role ?? this.role,
      status: status ?? this.status,
      joinedAt: joinedAt ?? this.joinedAt,
      displayName: displayName ?? this.displayName,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamMember &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'TeamMember(userId: $userId, role: ${role.name}, status: ${status.name})';
}
