import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../app/env.dart';
import '../mappers/auth_error_mapper.dart';

/// Raw response wrapper returned by [AuthRemoteDataSource.signUp].
class RemoteSignUpResponse {
  final User user;
  final bool requiresEmailVerification;

  const RemoteSignUpResponse({
    required this.user,
    required this.requiresEmailVerification,
  });
}

/// Abstract remote data source for Supabase Authentication.
abstract class AuthRemoteDataSource {
  /// Sign up a user with full name, email, and password.
  Future<RemoteSignUpResponse> signUp({
    required String fullName,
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

  /// Resend the Supabase signup verification email to [email].
  Future<void> resendVerificationEmail({
    required String email,
  });

  /// Re-checks the current Supabase session/user from the server to confirm
  /// whether the email address is now verified.
  ///
  /// Returns the verified [User] when confirmed, or `null` if no verified
  /// session exists on this device. Never fabricates verification status.
  Future<User?> checkVerificationStatus();

  /// Retrieve the current user from the active session.
  Future<User?> getCurrentUser();

  /// Stream of user auth state updates (never terminates on callback errors).
  Stream<User?> getAuthStateChanges();

  /// Broadcast stream of human-friendly deep-link auth callback errors
  /// (e.g. expired or invalid email verification links).
  Stream<String> getAuthCallbackErrors();

  /// Idempotently ensures the companion `users` row exists for legacy foreign
  /// keys without overwriting any existing user details.
  Future<void> ensureLegacyUserRecord({
    required String userId,
    String? email,
    String? fullName,
  });
}

/// Concrete implementation of [AuthRemoteDataSource] utilizing Supabase.
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient _client;
  final StreamController<String> _callbackErrorController =
      StreamController<String>.broadcast();

  GoTrueClient get _auth => _client.auth;

  AuthRemoteDataSourceImpl(this._client);

  @override
  Future<RemoteSignUpResponse> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();

    final response = await _auth.signUp(
      email: trimmedEmail,
      password: password,
      emailRedirectTo: Env.authRedirectUrl,
      data: {
        'full_name': trimmedName,
      },
    );

    final user = response.user;
    if (user == null) {
      throw const AuthException('Unable to create account right now.');
    }

    // When "Confirm email" is enabled in Supabase, signing up with an already
    // registered email returns an obfuscated User with an empty identities list
    // instead of throwing an error (anti-enumeration behavior).
    final identities = user.identities;
    if (identities != null && identities.isEmpty) {
      throw const AuthException(
        'User already registered',
        code: 'user_already_exists',
      );
    }

    final isVerifiedWithSession = response.session != null &&
        user.emailConfirmedAt != null &&
        user.emailConfirmedAt!.isNotEmpty;

    return RemoteSignUpResponse(
      user: user,
      requiresEmailVerification: !isVerifiedWithSession,
    );
  }

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    final response = await _auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    final user = response.user;
    if (user == null) {
      throw const AuthException('Login failed: user was null');
    }

    // Only touch legacy user record once email is verified & session is valid.
    if (user.emailConfirmedAt != null && user.emailConfirmedAt!.isNotEmpty) {
      final metaName = (user.userMetadata?['full_name'] as String?)?.trim();
      await ensureLegacyUserRecord(
        userId: user.id,
        email: user.email ?? email.trim(),
        fullName: metaName,
      );
    }

    return user;
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }

  @override
  Future<void> resetPassword({
    required String email,
  }) async {
    await _auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: Env.authRedirectUrl,
    );
  }

  @override
  Future<void> resendVerificationEmail({
    required String email,
  }) async {
    await _auth.resend(
      type: OtpType.signup,
      email: email.trim(),
      emailRedirectTo: Env.authRedirectUrl,
    );
  }

  @override
  Future<User?> checkVerificationStatus() async {
    final currentSession = _auth.currentSession;
    if (currentSession == null) {
      return null;
    }

    // Ask Supabase for the latest session/user truth rather than trusting
    // stale local state.
    try {
      final refreshed = await _auth.refreshSession();
      final user = refreshed.user ?? refreshed.session?.user;
      if (user != null &&
          user.emailConfirmedAt != null &&
          user.emailConfirmedAt!.isNotEmpty) {
        return user;
      }
    } on AuthException {
      // Fall back to getUser() if refresh token cannot be refreshed yet.
      final userResponse = await _auth.getUser();
      final user = userResponse.user;
      if (user != null &&
          user.emailConfirmedAt != null &&
          user.emailConfirmedAt!.isNotEmpty) {
        return user;
      }
    }

    return null;
  }

  @override
  Future<User?> getCurrentUser() async {
    return _auth.currentUser;
  }

  @override
  Stream<User?> getAuthStateChanges() {
    return Stream<User?>.multi((controller) {
      final subscription = _auth.onAuthStateChange.listen(
        (data) {
          controller.add(data.session?.user);
        },
        onError: (Object error, StackTrace stackTrace) {
          final message = AuthErrorMapper.mapCallbackError(error);
          if (!_callbackErrorController.isClosed) {
            _callbackErrorController.add(message);
          }
          // Keep the auth stream alive with the current session state.
          controller.add(_auth.currentUser);
        },
      );
      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Stream<String> getAuthCallbackErrors() => _callbackErrorController.stream;

  @override
  Future<void> ensureLegacyUserRecord({
    required String userId,
    String? email,
    String? fullName,
  }) async {
    // Some live DB foreign keys reference a companion `users` table.
    // Insert only if absent (never overwrite existing name/details).
    try {
      final existing = await _client
          .from('users')
          .select('id, full_name')
          .eq('id', userId)
          .maybeSingle();

      if (existing == null) {
        final resolvedName = (fullName != null && fullName.trim().isNotEmpty)
            ? fullName.trim()
            : (email?.split('@').first ?? 'Player');
        await _client.from('users').upsert(
          {
            'id': userId,
            'full_name': resolvedName,
            if (email != null) 'email': email,
          },
          onConflict: 'id',
          ignoreDuplicates: true,
        );
      } else if (fullName != null &&
          fullName.trim().isNotEmpty &&
          ((existing['full_name'] as String?)?.trim().isEmpty ?? true)) {
        await _client
            .from('users')
            .update({'full_name': fullName.trim()}).eq('id', userId);
      }
    } catch (_) {
      // Companion `users` table may not exist in all environments — ignore safely.
    }
  }
}
