import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/auth_user.dart';

/// Abstract repository interface for authentication actions.
abstract class AuthRepository {
  /// Sign up a new user with email and password.
  Future<Either<Failure, AuthUser>> signUp({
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

  /// Retrieve the current user's session if it exists.
  Future<Either<Failure, AuthUser?>> getCurrentUser();

  /// Stream of authentication state changes.
  Stream<AuthUser?> getAuthStateChanges();
}
