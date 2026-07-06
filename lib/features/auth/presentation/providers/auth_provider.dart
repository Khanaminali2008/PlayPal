import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_auth_state_changes_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';

// ── Data layer ───────────────────────────────────────────────────────────────

/// Provides the [AuthRemoteDataSource] backed by Supabase's [GoTrueClient].
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(ref.watch(supabaseAuthProvider));
});

/// Provides the concrete [AuthRepository] implementation.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});

// ── Use-case providers ────────────────────────────────────────────────────────

/// Login use case.
final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

/// Signup use case.
final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) {
  return SignUpUseCase(ref.watch(authRepositoryProvider));
});

/// Logout use case.
final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
});

/// Reset password use case.
final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>((ref) {
  return ResetPasswordUseCase(ref.watch(authRepositoryProvider));
});

/// Get current user use case (synchronous session check).
final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>((ref) {
  return GetCurrentUserUseCase(ref.watch(authRepositoryProvider));
});

/// Get auth state changes stream use case — consumed by [authStateProvider]
/// and [GoRouterRefreshStream] in [router.dart].
final getAuthStateChangesUseCaseProvider =
    Provider<GetAuthStateChangesUseCase>((ref) {
  return GetAuthStateChangesUseCase(ref.watch(authRepositoryProvider));
});

// ── Auth state stream ─────────────────────────────────────────────────────────

/// Reactive stream of the currently authenticated [AuthUser].
///
/// **Session persistence**: `supabase_flutter` stores the JWT in
/// `flutter_secure_storage` automatically. On app start, the Supabase client
/// restores the session and emits `AuthChangeEvent.initialSession` through
/// [onAuthStateChange], which populates this provider.
///
/// Downstream consumers:
/// - [router.dart] uses this to enforce auth route guards.
/// - [AuthWrapperScreen] waits for the first emission before navigating.
final authStateProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(getAuthStateChangesUseCaseProvider).call();
});

// ── Auth controller ───────────────────────────────────────────────────────────

/// Handles async auth mutations: login, signup, logout, reset password.
///
/// State type is `void` — callers check the return value (`bool`) for
/// success/failure, and the [authStateProvider] stream drives navigation.
/// Errors are stored as [AsyncError] and surfaced to the UI via
/// `ref.watch(authControllerProvider).error`.
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // No initial async work needed.
  }

  /// Signs in the user with [email] and [password].
  /// Returns `true` on success; `false` on failure (state set to [AsyncError]).
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(loginUseCaseProvider)
        .call(email: email, password: password);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        // GoRouter redirect handles navigation via authStateProvider stream.
        state = const AsyncData(null);
        return true;
      },
    );
  }

  /// Registers a new user with [email] and [password].
  /// Returns `true` on success; `false` on failure (state set to [AsyncError]).
  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(signUpUseCaseProvider)
        .call(email: email, password: password);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        // If email confirmation is disabled in Supabase, the user is
        // immediately logged in and authStateProvider fires the redirect.
        // If confirmation is required, the router stays put and the screen
        // shows a "check your inbox" snackbar.
        state = const AsyncData(null);
        return true;
      },
    );
  }

  /// Signs out the current user.
  /// Returns `true` on success; `false` on failure (state set to [AsyncError]).
  Future<bool> logout() async {
    state = const AsyncLoading();
    final result = await ref.read(logoutUseCaseProvider).call();

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        // authStateProvider will emit null → GoRouter redirects to /login.
        state = const AsyncData(null);
        return true;
      },
    );
  }

  /// Sends a password-reset email to [email].
  /// Returns `true` on success; `false` on failure (state set to [AsyncError]).
  Future<bool> resetPassword({required String email}) async {
    state = const AsyncLoading();
    final result = await ref
        .read(resetPasswordUseCaseProvider)
        .call(email: email);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        return true;
      },
    );
  }
}

/// Exposes [AuthController] mutations and async state.
final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
