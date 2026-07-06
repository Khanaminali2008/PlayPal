/// Role of a member within a team — mirrors `team_member_role` Postgres enum.
enum TeamMemberRole {
  captain,
  member;

  static TeamMemberRole fromString(String? value) {
    return TeamMemberRole.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TeamMemberRole.member,
    );
  }

  String get dbValue => name;

  String get label {
    switch (this) {
      case TeamMemberRole.captain:
        return 'Captain';
      case TeamMemberRole.member:
        return 'Member';
    }
  }
}
