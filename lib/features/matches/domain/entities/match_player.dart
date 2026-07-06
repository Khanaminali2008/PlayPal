import 'match_player_role.dart';
import 'match_player_status.dart';

/// Pure Dart domain entity representing a player's membership in a [Match].
///
/// Maps to the `match_players` table:
/// match_players(id, match_id, user_id, role, status, joined_at)
///
/// [displayName] is denormalised from a join on `profiles.full_name`.
class MatchPlayer {
  final String id;
  final String matchId;
  final String userId;
  final MatchPlayerRole role;
  final MatchPlayerStatus status;
  final DateTime joinedAt;

  /// Denormalised from `profiles(full_name)` — may be null if profile is absent.
  final String? displayName;

  const MatchPlayer({
    required this.id,
    required this.matchId,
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

  MatchPlayer copyWith({
    String? id,
    String? matchId,
    String? userId,
    MatchPlayerRole? role,
    MatchPlayerStatus? status,
    DateTime? joinedAt,
    String? displayName,
  }) {
    return MatchPlayer(
      id: id ?? this.id,
      matchId: matchId ?? this.matchId,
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
      other is MatchPlayer &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'MatchPlayer(userId: $userId, role: ${role.name}, status: ${status.name})';
}
