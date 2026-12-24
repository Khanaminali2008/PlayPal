import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:play_pal/app/app.dart';
import 'package:play_pal/app/shell_scaffold.dart';
import 'package:play_pal/core/errors/failures.dart';
import 'package:play_pal/features/auth/data/datasources/pending_verification_storage.dart';
import 'package:play_pal/features/auth/domain/entities/auth_user.dart';
import 'package:play_pal/features/auth/domain/entities/pending_verification.dart';
import 'package:play_pal/features/auth/domain/entities/sign_up_result.dart';
import 'package:play_pal/features/auth/domain/repositories/auth_repository.dart';
import 'package:play_pal/features/auth/presentation/providers/auth_provider.dart';
import 'package:play_pal/features/profile/domain/entities/profile.dart';
import 'package:play_pal/features/profile/domain/entities/user_sport.dart';
import 'package:play_pal/features/profile/domain/repositories/profile_repository.dart';
import 'package:play_pal/features/profile/presentation/providers/profile_provider.dart';
import 'package:play_pal/features/venues/domain/entities/court.dart';
import 'package:play_pal/features/venues/domain/entities/venue.dart';
import 'package:play_pal/features/venues/domain/entities/venue_facility.dart';
import 'package:play_pal/features/venues/domain/repositories/venue_repository.dart';
import 'package:play_pal/features/venues/presentation/providers/venue_provider.dart';

// ── Test Doubles ──────────────────────────────────────────────────────────────

class _FakePendingStorage implements PendingVerificationStorage {
  PendingVerification? value;

  _FakePendingStorage([this.value]);

  @override
  Future<void> clear() async => value = null;

  @override
  Future<PendingVerification?> read() async => value;

  @override
  Future<void> save(PendingVerification pending) async => value = pending;
}

class _FakeAuthRepository implements AuthRepository {
  final StreamController<AuthUser?> _authController =
      StreamController<AuthUser?>.broadcast();
  final StreamController<String> _callbackErrorController =
      StreamController<String>.broadcast();

  AuthUser? currentUser;
  int signUpCalls = 0;
  int resendCalls = 0;
  int checkStatusCalls = 0;
  int resetPasswordCalls = 0;
  String? lastSignUpFullName;
  Failure? signUpFailure;
  Failure? loginFailure;

  void emitUser(AuthUser? user) {
    currentUser = user;
    _authController.add(user);
  }

  void emitCallbackError(String message) {
    _callbackErrorController.add(message);
  }

  Future<void> dispose() async {
    await _authController.close();
    await _callbackErrorController.close();
  }

  @override
  Stream<AuthUser?> getAuthStateChanges() async* {
    yield currentUser;
    yield* _authController.stream;
  }

  @override
  Stream<String> getAuthCallbackErrors() => _callbackErrorController.stream;

  @override
  Future<Either<Failure, AuthUser?>> getCurrentUser() async =>
      Right(currentUser);

  @override
  Future<Either<Failure, SignUpResult>> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    signUpCalls++;
    lastSignUpFullName = fullName;
    if (signUpFailure != null) {
      return Left(signUpFailure!);
    }
    return Right(
      SignUpResult(
        user: AuthUser(
          id: 'user-123',
          email: email,
          fullName: fullName,
          isEmailVerified: false,
        ),
        requiresEmailVerification: true,
      ),
    );
  }

  @override
  Future<Either<Failure, AuthUser>> login({
    required String email,
    required String password,
  }) async {
    if (loginFailure != null) {
      return Left(loginFailure!);
    }
    final user = AuthUser(
      id: 'existing-user',
      email: email,
      fullName: 'Existing Player',
      isEmailVerified: true,
      emailConfirmedAt: DateTime(2026, 1, 1),
    );
    emitUser(user);
    return Right(user);
  }

  @override
  Future<Either<Failure, void>> logout() async {
    emitUser(null);
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> resetPassword({required String email}) async {
    resetPasswordCalls++;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> resendVerificationEmail({
    required String email,
  }) async {
    resendCalls++;
    return const Right(null);
  }

  @override
  Future<Either<Failure, AuthUser?>> checkVerificationStatus() async {
    checkStatusCalls++;
    if (currentUser != null && currentUser!.isEmailVerified) {
      return Right(currentUser);
    }
    return const Right(null);
  }

  @override
  Future<void> ensureLegacyUserRecord({
    required String userId,
    String? email,
    String? fullName,
  }) async {}
}

class _FakeProfileRepository implements ProfileRepository {
  final Map<String, Profile> profilesById = {};
  final List<UserSport> sports = [];
  int upsertCalls = 0;

  @override
  Future<Either<Failure, Profile?>> getProfile({required String userId}) async {
    return Right(profilesById[userId]);
  }

  @override
  Future<Either<Failure, Profile>> upsertProfile({
    required Profile profile,
  }) async {
    upsertCalls++;
    profilesById[profile.id] = profile;
    return Right(profile);
  }

  @override
  Future<Either<Failure, List<UserSport>>> getUserSports({
    required String userId,
  }) async {
    return Right(sports.where((s) => s.userId == userId).toList());
  }

  @override
  Future<Either<Failure, UserSport>> addUserSport({
    required UserSport sport,
  }) async {
    final created = sport.copyWith(id: 'sport-${sports.length + 1}');
    sports.add(created);
    return Right(created);
  }

  @override
  Future<Either<Failure, UserSport>> updateUserSport({
    required UserSport sport,
  }) async {
    return Right(sport);
  }

  @override
  Future<Either<Failure, void>> deleteUserSport({
    required String sportId,
  }) async {
    sports.removeWhere((s) => s.id == sportId);
    return const Right(null);
  }
}

class _FakeVenueRepository implements VenueRepository {
  @override
  Future<Either<Failure, List<Venue>>> getVenues({String? city}) async =>
      const Right([]);

  @override
  Future<Either<Failure, Venue>> getVenueById({required String id}) async =>
      const Left(ServerFailure('Not found'));

  @override
  Future<Either<Failure, List<VenueFacility>>> getFacilities({
    required String venueId,
  }) async =>
      const Right([]);

  @override
  Future<Either<Failure, List<Court>>> getCourts({
    required String venueId,
  }) async =>
      const Right([]);
}

Widget _buildTestApp({
  required _FakeAuthRepository authRepo,
  required _FakeProfileRepository profileRepo,
  required _FakePendingStorage pendingStorage,
}) {
  return ProviderScope(
    overrides: [
      authRepositoryProvider.overrideWithValue(authRepo),
      profileRepositoryProvider.overrideWithValue(profileRepo),
      venueRepositoryProvider.overrideWithValue(_FakeVenueRepository()),
      pendingVerificationStorageProvider.overrideWithValue(pendingStorage),
    ],
    child: const PlayPalApp(),
  );
}

void main() {
  testWidgets(
    'Full seamless journey: Sign Up -> Verify Email -> Complete Profile -> Home',
    (WidgetTester tester) async {
      final authRepo = _FakeAuthRepository();
      final profileRepo = _FakeProfileRepository();
      final pendingStorage = _FakePendingStorage();

      await tester.pumpWidget(
        _buildTestApp(
          authRepo: authRepo,
          profileRepo: profileRepo,
          pendingStorage: pendingStorage,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Navigate from Login -> Sign Up
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      expect(find.text('Create Account'), findsWidgets);

      // 2. Fill Create Account form
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Amin Khan',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'amin@playpal.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'PlayPal123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm Password'),
        'PlayPal123',
      );

      final createBtn = find.widgetWithText(ElevatedButton, 'Create Account');
      await tester.ensureVisible(createBtn);
      await tester.tap(createBtn);
      await tester.pumpAndSettle();

      // Verify signup sent full name and persisted non-sensitive pending metadata
      expect(authRepo.signUpCalls, 1);
      expect(authRepo.lastSignUpFullName, 'Amin Khan');
      expect(pendingStorage.value?.email, 'amin@playpal.com');
      expect(pendingStorage.value?.fullName, 'Amin Khan');

      // 3. Dedicated Email Verification screen is displayed with email & cooldown
      expect(find.text('Check Your Email'), findsOneWidget);
      expect(find.text('amin@playpal.com'), findsOneWidget);
      expect(find.textContaining('Resend Email in'), findsOneWidget);

      // 4. Checking status before actual Supabase verification does NOT fake success
      final checkBtn = find.text("I've Verified My Email");
      await tester.ensureVisible(checkBtn);
      await tester.tap(checkBtn);
      await tester.pumpAndSettle();
      expect(authRepo.checkStatusCalls, 1);
      expect(find.text('Email Verified!'), findsNothing);

      // 5. Simulate Supabase confirming email via deep-link callback
      authRepo.emitUser(
        AuthUser(
          id: 'user-123',
          email: 'amin@playpal.com',
          fullName: 'Amin Khan',
          isEmailVerified: true,
          emailConfirmedAt: DateTime(2026, 12, 22),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Brief verified confirmation state appears
      expect(find.text('Email Verified!'), findsOneWidget);

      // Wait for auto-redirect to Complete Profile onboarding screen
      await tester.pump(const Duration(milliseconds: 1400));
      await tester.pumpAndSettle();

      // 6. Complete Profile screen has Full Name pre-filled from registration
      expect(find.text('Complete Your Profile'), findsOneWidget);
      expect(find.text('Email Verified'), findsOneWidget);
      expect(find.text('Amin Khan'), findsOneWidget);

      // Fill remaining profile info (City) and finish onboarding
      await tester.enterText(
        find.widgetWithText(TextFormField, 'City'),
        'Karachi',
      );
      final finishBtn = find.text('Start Playing ⚡');
      await tester.ensureVisible(finishBtn);
      await tester.tap(finishBtn);
      await tester.pumpAndSettle();

      // 7. Profile created once, pending storage cleared, landed on PlayPal Home
      expect(profileRepo.upsertCalls, 1);
      expect(profileRepo.profilesById['user-123']?.fullName, 'Amin Khan');
      expect(profileRepo.profilesById['user-123']?.city, 'Karachi');
      expect(pendingStorage.value, isNull);
      expect(find.byType(ShellScaffold), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);

      await authRepo.dispose();
    },
  );

  testWidgets(
    'Unverified user session is blocked from protected routes and held on verification',
    (WidgetTester tester) async {
      final authRepo = _FakeAuthRepository()
        ..currentUser = const AuthUser(
          id: 'unverified-1',
          email: 'pending@playpal.com',
          isEmailVerified: false,
        );
      final profileRepo = _FakeProfileRepository();
      final pendingStorage = _FakePendingStorage(
        const PendingVerification(email: 'pending@playpal.com'),
      );

      await tester.pumpWidget(
        _buildTestApp(
          authRepo: authRepo,
          profileRepo: profileRepo,
          pendingStorage: pendingStorage,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Check Your Email'), findsOneWidget);
      expect(find.byType(ShellScaffold), findsNothing);

      await authRepo.dispose();
    },
  );

  testWidgets(
    'Expired/invalid verification link callback error shows friendly inline banner',
    (WidgetTester tester) async {
      final authRepo = _FakeAuthRepository();
      final profileRepo = _FakeProfileRepository();
      final pendingStorage = _FakePendingStorage(
        const PendingVerification(email: 'expired@playpal.com'),
      );

      await tester.pumpWidget(
        _buildTestApp(
          authRepo: authRepo,
          profileRepo: profileRepo,
          pendingStorage: pendingStorage,
        ),
      );
      await tester.pumpAndSettle();

      // App resumes at EmailVerificationScreen for pending signup
      expect(find.text('Check Your Email'), findsOneWidget);

      // Simulate expired verification deep link error from SupabaseAuth
      authRepo.emitCallbackError(
        'This verification link has expired. Please request a new verification email.',
      );
      await tester.pumpAndSettle();

      expect(
        find.text(
          'This verification link has expired. Please request a new verification email.',
        ),
        findsOneWidget,
      );

      // Resend verification email works and starts cooldown
      final resendBtn = find.text('Resend Verification Email');
      await tester.ensureVisible(resendBtn);
      await tester.tap(resendBtn);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(authRepo.resendCalls, 1);
      expect(find.textContaining('Resend Email in'), findsOneWidget);

      await authRepo.dispose();
    },
  );

  testWidgets(
    'Existing verified user with profile logs in directly to Home (skips onboarding)',
    (WidgetTester tester) async {
      final authRepo = _FakeAuthRepository();
      final profileRepo = _FakeProfileRepository()
        ..profilesById['existing-user'] = const Profile(
          id: 'existing-user',
          fullName: 'Existing Player',
          city: 'Lahore',
        );
      final pendingStorage = _FakePendingStorage();

      await tester.pumpWidget(
        _buildTestApp(
          authRepo: authRepo,
          profileRepo: profileRepo,
          pendingStorage: pendingStorage,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'existing@playpal.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret123',
      );
      await tester.tap(find.text("Let's Play! ⚡"));
      await tester.pumpAndSettle();

      expect(find.text('Complete Your Profile'), findsNothing);
      expect(find.byType(ShellScaffold), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);

      await authRepo.dispose();
    },
  );

  testWidgets(
    'Login with unconfirmed email shows Verify Email shortcut and Forgot Password works',
    (WidgetTester tester) async {
      final authRepo = _FakeAuthRepository()
        ..loginFailure = const EmailNotConfirmedFailure();
      final profileRepo = _FakeProfileRepository();
      final pendingStorage = _FakePendingStorage();

      await tester.pumpWidget(
        _buildTestApp(
          authRepo: authRepo,
          profileRepo: profileRepo,
          pendingStorage: pendingStorage,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'unconfirmed@playpal.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'PlayPal123',
      );
      await tester.tap(find.text("Let's Play! ⚡"));
      await tester.pumpAndSettle();

      expect(find.text('Verify Email / Resend Link'), findsOneWidget);

      // Forgot Password flow still accessible
      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();
      expect(find.text('Send Reset Link'), findsOneWidget);

      await authRepo.dispose();
    },
  );

  testWidgets(
    'Already-registered email displays friendly error and stays on SignupScreen',
    (WidgetTester tester) async {
      final authRepo = _FakeAuthRepository()
        ..signUpFailure = const AuthFailure(
          'An account with this email already exists. Please log in instead or reset your password.',
        );
      final profileRepo = _FakeProfileRepository();
      final pendingStorage = _FakePendingStorage();

      await tester.pumpWidget(
        _buildTestApp(
          authRepo: authRepo,
          profileRepo: profileRepo,
          pendingStorage: pendingStorage,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Amin Khan',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'taken@playpal.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'PlayPal123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm Password'),
        'PlayPal123',
      );

      final createBtn = find.widgetWithText(ElevatedButton, 'Create Account');
      await tester.ensureVisible(createBtn);
      await tester.tap(createBtn);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'An account with this email already exists. Please log in instead or reset your password.',
        ),
        findsOneWidget,
      );
      expect(find.text('Check Your Email'), findsNothing);
      expect(pendingStorage.value, isNull);

      await authRepo.dispose();
    },
  );

  testWidgets(
    'Restored verified session on app start navigates directly to PlayPal Home',
    (WidgetTester tester) async {
      final authRepo = _FakeAuthRepository()
        ..currentUser = AuthUser(
          id: 'persisted-user',
          email: 'persisted@playpal.com',
          fullName: 'Persisted Player',
          isEmailVerified: true,
          emailConfirmedAt: DateTime(2026, 12, 22),
        );
      final profileRepo = _FakeProfileRepository()
        ..profilesById['persisted-user'] = const Profile(
          id: 'persisted-user',
          fullName: 'Persisted Player',
          city: 'Islamabad',
        );
      final pendingStorage = _FakePendingStorage();

      await tester.pumpWidget(
        _buildTestApp(
          authRepo: authRepo,
          profileRepo: profileRepo,
          pendingStorage: pendingStorage,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ShellScaffold), findsOneWidget);
      expect(find.text('Explore'), findsOneWidget);
      expect(find.text("Let's Play! ⚡"), findsNothing);
      expect(find.text('Complete Your Profile'), findsNothing);

      await authRepo.dispose();
    },
  );
}
