import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/auth_user.dart';
import '../entities/sign_up_result.dart';

/// Abstract repository interface for authentication actions.
abstract class AuthRepository {
  /// Sign up a new user with full name, email, and password.
  Future<Either<Failure, SignUpResult>> signUp({
    required String fullName,
    required String email,
    required String password,
  });

  /// Log in an existing user with email and password.
  Future<Either<Failure, AuthUser>> login({
    required String email,
    required String password,
  });

  /// Log out the currently authenticated user.
  Future<Either<Failure, void>> logout();

  /// Send a password reset email to the specified address.
  Future<Either<Failure, void>> resetPassword({
    required String email,
  });

  /// Resend the verification email for an unconfirmed account.
  Future<Either<Failure, void>> resendVerificationEmail({
    required String email,
  });

  /// Refresh the active Supabase session and return the verified [AuthUser],
  /// or `null` if the user is not yet verified on this device.
  Future<Either<Failure, AuthUser?>> checkVerificationStatus();

  /// Retrieve the current user's session if it exists.
  Future<Either<Failure, AuthUser?>> getCurrentUser();

  /// Stream of authentication state changes.
  Stream<AuthUser?> getAuthStateChanges();

  /// Stream of human-friendly deep-link auth callback errors.
  Stream<String> getAuthCallbackErrors();

  /// Safely ensures the optional legacy `users` record exists without
  /// overwriting user-entered profile data.
  Future<void> ensureLegacyUserRecord({
    required String userId,
    String? email,
    String? fullName,
  });
}
