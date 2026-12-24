import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../../../shared/providers/supabase_provider.dart';
import '../../../profile/presentation/providers/profile_provider.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/pending_verification_storage.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/pending_verification.dart';
import '../../domain/entities/sign_up_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/check_verification_status_usecase.dart';
import '../../domain/usecases/get_auth_state_changes_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/resend_verification_email_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';

// ── Storage & Data layer ─────────────────────────────────────────────────────

final secureStorageProvider = Provider<SecureStorage>((ref) {
  return SecureStorage();
});

final pendingVerificationStorageProvider =
    Provider<PendingVerificationStorage>((ref) {
  return PendingVerificationStorageImpl(ref.watch(secureStorageProvider));
});

/// Provides the [AuthRemoteDataSource] backed by Supabase's [GoTrueClient].
final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

/// Provides the concrete [AuthRepository] implementation.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
});

// ── Use-case providers ────────────────────────────────────────────────────────

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

final signUpUseCaseProvider = Provider<SignUpUseCase>((ref) {
  return SignUpUseCase(ref.watch(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
});

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>((ref) {
  return ResetPasswordUseCase(ref.watch(authRepositoryProvider));
});

final resendVerificationEmailUseCaseProvider =
    Provider<ResendVerificationEmailUseCase>((ref) {
  return ResendVerificationEmailUseCase(ref.watch(authRepositoryProvider));
});

final checkVerificationStatusUseCaseProvider =
    Provider<CheckVerificationStatusUseCase>((ref) {
  return CheckVerificationStatusUseCase(ref.watch(authRepositoryProvider));
});

final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>((ref) {
  return GetCurrentUserUseCase(ref.watch(authRepositoryProvider));
});

/// Get auth state changes stream use case — consumed by [authStateProvider].
final getAuthStateChangesUseCaseProvider =
    Provider<GetAuthStateChangesUseCase>((ref) {
  return GetAuthStateChangesUseCase(ref.watch(authRepositoryProvider));
});

// ── Auth state stream ─────────────────────────────────────────────────────────

/// Reactive stream of the currently authenticated [AuthUser].
///
/// **Session persistence**: `supabase_flutter` persists the JWT and refresh
/// token across app restarts automatically. On app start, Supabase restores the
/// session and emits `AuthChangeEvent.initialSession` through
/// [onAuthStateChange], which populates this provider.
final authStateProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(getAuthStateChangesUseCaseProvider).call();
});

// ── Deep-link callback error state ───────────────────────────────────────────

/// Holds the latest human-friendly error received from an incoming auth deep
/// link (e.g. an expired or invalid email verification link).
class AuthCallbackErrorNotifier extends Notifier<String?> {
  StreamSubscription<String>? _subscription;

  @override
  String? build() {
    final repo = ref.watch(authRepositoryProvider);
    _subscription?.cancel();
    _subscription = repo.getAuthCallbackErrors().listen((message) {
      state = message;
    });
    ref.onDispose(() {
      _subscription?.cancel();
    });
    return null;
  }

  void setError(String message) => state = message;

  void clear() => state = null;
}

final authCallbackErrorProvider =
    NotifierProvider<AuthCallbackErrorNotifier, String?>(
  AuthCallbackErrorNotifier.new,
);

/// Holds the email address if a login attempt was rejected specifically
/// because the account's email is not yet confirmed.
final unconfirmedLoginEmailProvider = StateProvider<String?>((ref) => null);

// ── Pending verification state ───────────────────────────────────────────────

/// Manages non-sensitive pending registration metadata (email + full name)
/// stored securely while awaiting email verification and onboarding.
class PendingVerificationNotifier extends AsyncNotifier<PendingVerification?> {
  @override
  Future<PendingVerification?> build() async {
    return ref.watch(pendingVerificationStorageProvider).read();
  }

  Future<void> save(PendingVerification pending) async {
    await ref.read(pendingVerificationStorageProvider).save(pending);
    state = AsyncData(pending);
  }

  Future<void> clear() async {
    await ref.read(pendingVerificationStorageProvider).clear();
    state = const AsyncData(null);
  }
}

final pendingVerificationProvider =
    AsyncNotifierProvider<PendingVerificationNotifier, PendingVerification?>(
  PendingVerificationNotifier.new,
);

// ── Onboarding status state ──────────────────────────────────────────────────

/// Indicates whether an authenticated, verified user still needs to complete
/// their initial PlayPal profile setup.
enum OnboardingStatus {
  needsOnboarding,
  completed,
}

class OnboardingStatusNotifier extends AsyncNotifier<OnboardingStatus> {
  @override
  Future<OnboardingStatus> build() async {
    final authState = ref.watch(authStateProvider);
    final user = authState.valueOrNull;

    // Unauthenticated or unverified users are gated by auth routes first.
    if (user == null || !user.isEmailVerified) {
      return OnboardingStatus.completed;
    }

    final pending = await ref.read(pendingVerificationStorageProvider).read();
    final hasPendingForUser = pending != null &&
        pending.email.trim().toLowerCase() == user.email.trim().toLowerCase();

    final profileResult =
        await ref.read(getProfileUseCaseProvider).call(userId: user.id);

    return profileResult.fold(
      // If fetching profile fails transiently (e.g. offline), only show
      // onboarding if this user just registered on this device.
      (_) => hasPendingForUser
          ? OnboardingStatus.needsOnboarding
          : OnboardingStatus.completed,
      (profile) {
        // Brand-new user with no row in `profiles` table yet → complete profile.
        if (profile == null) {
          return OnboardingStatus.needsOnboarding;
        }
        // User just signed up & verified on this device, and hasn't filled
        // remaining profile details (city) yet → complete profile.
        final hasCity = profile.city?.trim().isNotEmpty == true;
        final hasName = profile.fullName?.trim().isNotEmpty == true;
        if (!hasName || (hasPendingForUser && !hasCity)) {
          return OnboardingStatus.needsOnboarding;
        }
        return OnboardingStatus.completed;
      },
    );
  }

  /// Marks onboarding complete immediately (called after saving or skipping
  /// profile setup) so GoRouter transitions directly to Home without delay.
  void markCompleted() {
    state = const AsyncData(OnboardingStatus.completed);
  }
}

final onboardingStatusProvider =
    AsyncNotifierProvider<OnboardingStatusNotifier, OnboardingStatus>(
  OnboardingStatusNotifier.new,
);

// ── Auth controller ───────────────────────────────────────────────────────────

/// Handles async auth mutations: login, signup, verification, logout, and
/// password reset.
class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {
    // No initial async work needed.
  }

  /// Clears any previously surfaced error banner or unconfirmed-email hint.
  void clearError() {
    if (state.hasError) {
      state = const AsyncData(null);
    }
    ref.read(unconfirmedLoginEmailProvider.notifier).state = null;
    ref.read(authCallbackErrorProvider.notifier).clear();
  }

  /// Signs in the user with [email] and [password].
  /// Returns `true` on success; `false` on failure (state set to [AsyncError]).
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    ref.read(unconfirmedLoginEmailProvider.notifier).state = null;
    ref.read(authCallbackErrorProvider.notifier).clear();

    final trimmedEmail = email.trim();
    final result = await ref
        .read(loginUseCaseProvider)
        .call(email: trimmedEmail, password: password);

    return result.fold(
      (failure) {
        if (failure is EmailNotConfirmedFailure) {
          ref.read(unconfirmedLoginEmailProvider.notifier).state = trimmedEmail;
        }
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (user) async {
        // If another email was stored as pending verification, clear it now.
        final pending = ref.read(pendingVerificationProvider).valueOrNull;
        if (pending != null &&
            pending.email.toLowerCase() != user.email.toLowerCase()) {
          await ref.read(pendingVerificationProvider.notifier).clear();
        }
        state = const AsyncData(null);
        return true;
      },
    );
  }

  /// Registers a new user with [fullName], [email], and [password].
  ///
  /// Returns [SignUpResult] on success; `null` on failure (state set to
  /// [AsyncError]). Prevents duplicate requests while a signup is in flight.
  Future<SignUpResult?> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    ref.read(unconfirmedLoginEmailProvider.notifier).state = null;
    ref.read(authCallbackErrorProvider.notifier).clear();

    final trimmedName = fullName.trim();
    final trimmedEmail = email.trim();

    final result = await ref.read(signUpUseCaseProvider).call(
          fullName: trimmedName,
          email: trimmedEmail,
          password: password,
        );

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return null;
      },
      (signUpResult) async {
        // Persist non-sensitive pending registration details (NEVER password)
        // so EmailVerificationScreen and CompleteProfileScreen can recover
        // them cleanly even across app restarts.
        await ref.read(pendingVerificationProvider.notifier).save(
              PendingVerification(
                email: trimmedEmail,
                fullName: trimmedName,
              ),
            );
        state = const AsyncData(null);
        return signUpResult;
      },
    );
  }

  /// Resends the signup verification email to [email].
  Future<bool> resendVerificationEmail({required String email}) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    ref.read(authCallbackErrorProvider.notifier).clear();

    final result = await ref
        .read(resendVerificationEmailUseCaseProvider)
        .call(email: email.trim());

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

  /// Checks with Supabase whether the active session's email has been verified.
  ///
  /// Returns the verified [AuthUser] if confirmed, or `null` if not yet
  /// verified on this device. Sets [AsyncError] only on real server/network
  /// failures.
  Future<AuthUser?> checkVerificationStatus() async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    ref.read(authCallbackErrorProvider.notifier).clear();

    final result = await ref.read(checkVerificationStatusUseCaseProvider).call();

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return null;
      },
      (verifiedUser) {
        state = const AsyncData(null);
        return verifiedUser;
      },
    );
  }

  /// Signs out the current user and clears transient onboarding/profile caches.
  Future<bool> logout() async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref.read(logoutUseCaseProvider).call();

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) async {
        await ref.read(pendingVerificationProvider.notifier).clear();
        ref.invalidate(profileNotifierProvider);
        ref.invalidate(userSportsNotifierProvider);
        ref.read(unconfirmedLoginEmailProvider.notifier).state = null;
        ref.read(authCallbackErrorProvider.notifier).clear();
        state = const AsyncData(null);
        return true;
      },
    );
  }

  /// Sends a password-reset email to [email].
  Future<bool> resetPassword({required String email}) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(resetPasswordUseCaseProvider)
        .call(email: email.trim());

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
