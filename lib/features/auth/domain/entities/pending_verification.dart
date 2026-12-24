/// Non-sensitive registration metadata stored temporarily while a newly
/// registered user completes email verification and profile onboarding.
///
/// Passwords are NEVER stored here.
class PendingVerification {
  final String email;
  final String? fullName;

  const PendingVerification({
    required this.email,
    this.fullName,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PendingVerification &&
          runtimeType == other.runtimeType &&
          email == other.email &&
          fullName == other.fullName;

  @override
  int get hashCode => email.hashCode ^ fullName.hashCode;

  @override
  String toString() =>
      'PendingVerification(email: $email, fullName: $fullName)';
}
