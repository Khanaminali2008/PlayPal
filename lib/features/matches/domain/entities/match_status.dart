/// Status of a [Match] record — mirrors the `match_status` Postgres enum.
enum MatchStatus {
  open,
  full,
  cancelled,
  completed;

  static MatchStatus fromString(String? value) {
    return MatchStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => MatchStatus.open,
    );
  }

  String get dbValue => name;

  String get label {
    switch (this) {
      case MatchStatus.open:
        return 'Open';
      case MatchStatus.full:
        return 'Full';
      case MatchStatus.cancelled:
        return 'Cancelled';
      case MatchStatus.completed:
        return 'Completed';
    }
  }

  /// Whether a creator may cancel this match.
  bool get isCancellable =>
      this == MatchStatus.open || this == MatchStatus.full;

  /// Whether users may still join this match.
  bool get isJoinable => this == MatchStatus.open;
}
