/// Pure Dart business object representing an authenticated user.
class AuthUser {
  final String id;
  final String email;

  /// Full name captured in Supabase Auth `user_metadata` during sign-up.
  final String? fullName;

  /// Whether the user's email address has been confirmed by Supabase.
  final bool isEmailVerified;

  /// Timestamp when Supabase confirmed the user's email address, if available.
  final DateTime? emailConfirmedAt;

  const AuthUser({
    required this.id,
    required this.email,
    this.fullName,
    this.isEmailVerified = true,
    this.emailConfirmedAt,
  });

  AuthUser copyWith({
    String? id,
    String? email,
    String? fullName,
    bool? isEmailVerified,
    DateTime? emailConfirmedAt,
  }) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      emailConfirmedAt: emailConfirmedAt ?? this.emailConfirmedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthUser &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email &&
          fullName == other.fullName &&
          isEmailVerified == other.isEmailVerified &&
          emailConfirmedAt == other.emailConfirmedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      email.hashCode ^
      fullName.hashCode ^
      isEmailVerified.hashCode ^
      emailConfirmedAt.hashCode;

  @override
  String toString() =>
      'AuthUser(id: $id, email: $email, fullName: $fullName, isEmailVerified: $isEmailVerified)';
}
