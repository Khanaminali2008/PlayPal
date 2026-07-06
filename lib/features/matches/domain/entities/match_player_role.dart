/// Role of a player within a match — mirrors `match_player_role` Postgres enum.
enum MatchPlayerRole {
  organizer,
  player;

  static MatchPlayerRole fromString(String? value) {
    return MatchPlayerRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MatchPlayerRole.player,
    );
  }

  String get dbValue => name;

  String get label {
    switch (this) {
      case MatchPlayerRole.organizer:
        return 'Organizer';
      case MatchPlayerRole.player:
        return 'Player';
    }
  }
}
