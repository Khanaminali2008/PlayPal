import 'package:supabase_flutter/supabase_flutter.dart';

/// Abstract remote data source for Supabase Authentication.
abstract class AuthRemoteDataSource {
  /// Sign up a user with email and password.
  Future<User> signUp({
    required String email,
    required String password,
  });

  /// Log in a user with email and password.
  Future<User> login({
    required String email,
    required String password,
  });

  /// Log out the currently authenticated user.
  Future<void> logout();

  /// Send a password reset email to the user.
  Future<void> resetPassword({
    required String email,
  });

  /// Retrieve the current user from the session.
  Future<User?> getCurrentUser();

  /// Stream of user auth state updates.
  Stream<User?> getAuthStateChanges();
}

/// Concrete implementation of [AuthRemoteDataSource] utilizing Supabase.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final GoTrueClient _supabaseAuth;

  AuthRemoteDataSourceImpl(this._supabaseAuth);

  @override
  Future<User> signUp({
    required String email,
    required String password,
  }) async {
    final response = await _supabaseAuth.signUp(
      email: email,
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Signup failed: user was null');
    }
    return user;
  }

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await _supabaseAuth.signInWithPassword(
      email: email,
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Login failed: user was null');
    }
    return user;
  }

  @override
  Future<void> logout() async {
    await _supabaseAuth.signOut();
  }

  @override
  Future<void> resetPassword({
    required String email,
  }) async {
    await _supabaseAuth.resetPasswordForEmail(email);
  }

  @override
  Future<User?> getCurrentUser() async {
    return _supabaseAuth.currentUser;
  }

  @override
  Stream<User?> getAuthStateChanges() {
    return _supabaseAuth.onAuthStateChange.map((data) => data.session?.user);
  }
}
