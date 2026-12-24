import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:play_pal/app/app.dart';
import 'package:play_pal/core/errors/failures.dart';
import 'package:play_pal/features/auth/data/datasources/pending_verification_storage.dart';
import 'package:play_pal/features/auth/domain/entities/auth_user.dart';
import 'package:play_pal/features/auth/domain/entities/pending_verification.dart';
import 'package:play_pal/features/auth/domain/entities/sign_up_result.dart';
import 'package:play_pal/features/auth/domain/repositories/auth_repository.dart';
import 'package:play_pal/features/auth/presentation/providers/auth_provider.dart';

class _InMemoryPendingStorage implements PendingVerificationStorage {
  PendingVerification? _value;

  @override
  Future<void> clear() async => _value = null;

  @override
  Future<PendingVerification?> read() async => _value;

  @override
  Future<void> save(PendingVerification pending) async => _value = pending;
}

class _MockAuthRepository implements AuthRepository {
  @override
  Stream<AuthUser?> getAuthStateChanges() => Stream.value(null);

  @override
  Stream<String> getAuthCallbackErrors() => const Stream.empty();

  @override
  Future<Either<Failure, AuthUser?>> getCurrentUser() async =>
      const Right(null);

  @override
  Future<Either<Failure, AuthUser?>> checkVerificationStatus() async =>
      const Right(null);

  @override
  Future<Either<Failure, AuthUser>> login({
    required String email,
    required String password,
  }) async {
    return const Left(AuthFailure('Mock login'));
  }

  @override
  Future<Either<Failure, void>> logout() async => const Right(null);

  @override
  Future<Either<Failure, void>> resetPassword({
    required String email,
  }) async =>
      const Right(null);

  @override
  Future<Either<Failure, void>> resendVerificationEmail({
    required String email,
  }) async =>
      const Right(null);

  @override
  Future<Either<Failure, SignUpResult>> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    return const Left(AuthFailure('Mock signup'));
  }

  @override
  Future<void> ensureLegacyUserRecord({
    required String userId,
    String? email,
    String? fullName,
  }) async {}
}

void main() {
  testWidgets('App loads and displays login screen controls',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_MockAuthRepository()),
          pendingVerificationStorageProvider
              .overrideWithValue(_InMemoryPendingStorage()),
        ],
        child: const PlayPalApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text("Let's Play! ⚡"), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);
  });
}
