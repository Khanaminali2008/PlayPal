/// Membership status of a [MatchPlayer] record —
/// mirrors the `match_player_status` Postgres enum.
enum MatchPlayerStatus {
  active,
  left,
  kicked;

  static MatchPlayerStatus fromString(String? value) {
    return MatchPlayerStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MatchPlayerStatus.active,
    );
  }

  String get dbValue => name;

  String get label {
    switch (this) {
      case MatchPlayerStatus.active:
        return 'Active';
      case MatchPlayerStatus.left:
        return 'Left';
      case MatchPlayerStatus.kicked:
        return 'Kicked';
    }
  }
}
