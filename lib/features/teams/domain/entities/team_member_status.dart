/// Membership status of a [TeamMember] row —
/// mirrors the `team_member_status` Postgres enum.
enum TeamMemberStatus {
  active,
  left,
  kicked;

  static TeamMemberStatus fromString(String? value) {
    return TeamMemberStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TeamMemberStatus.active,
    );
  }

  String get dbValue => name;

  String get label {
    switch (this) {
      case TeamMemberStatus.active:
        return 'Active';
      case TeamMemberStatus.left:
        return 'Left';
      case TeamMemberStatus.kicked:
        return 'Kicked';
    }
  }
}
