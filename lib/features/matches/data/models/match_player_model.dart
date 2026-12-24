import '../../domain/entities/match_player.dart';
import '../../domain/entities/match_player_role.dart';
import '../../domain/entities/match_player_status.dart';

/// Data model extending [MatchPlayer] with JSON serialisation for Supabase rows.
///
/// Schema: match_players(id, match_id, user_id, role, status, joined_at)
///
/// The datasource joins `profiles(full_name)` to hydrate [displayName].
class MatchPlayerModel extends MatchPlayer {
  const MatchPlayerModel({
    required super.id,
    required super.matchId,
    required super.userId,
    required super.role,
    required super.status,
    required super.joinedAt,
    super.displayName,
  });

  factory MatchPlayerModel.fromJson(Map<String, dynamic> json) {
    // Nested profile row from Supabase join: profiles(full_name)
    final profileJson = json['profiles'] as Map<String, dynamic>?;

    // joined_at may not exist before migration — fall back to created_at.
    final joinedRaw = (json['joined_at'] ?? json['created_at']) as String?;

    return MatchPlayerModel(
      id: json['id'] as String,
      matchId: json['match_id'] as String,
      userId: json['user_id'] as String,
      role: MatchPlayerRole.fromString(json['role'] as String?),
      status: MatchPlayerStatus.fromString(json['status'] as String?),
      joinedAt: joinedRaw != null
          ? DateTime.parse(joinedRaw).toLocal()
          : DateTime.now(),
      displayName: profileJson?['full_name'] as String?,
    );
  }

  /// Payload for inserting a new player row (join a match).
  Map<String, dynamic> toInsertJson() {
    return {
      'match_id': matchId,
      'user_id': userId,
      'role': role.dbValue,
      'status': MatchPlayerStatus.active.dbValue,
    };
  }
}
