import 'auth_user.dart';

/// Result returned by a successful Supabase registration request.
///
/// When email confirmation is enabled in Supabase (production default),
/// [requiresEmailVerification] is `true` and no authenticated session is
/// established until the user opens the verification link.
class SignUpResult {
  final AuthUser user;
  final bool requiresEmailVerification;

  const SignUpResult({
    required this.user,
    required this.requiresEmailVerification,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SignUpResult &&
          runtimeType == other.runtimeType &&
          user == other.user &&
          requiresEmailVerification == other.requiresEmailVerification;

  @override
  int get hashCode => user.hashCode ^ requiresEmailVerification.hashCode;

  @override
  String toString() =>
      'SignUpResult(user: $user, requiresEmailVerification: $requiresEmailVerification)';
}
