import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';

import 'package:play_pal/app/app.dart';
import 'package:play_pal/features/auth/domain/entities/auth_user.dart';
import 'package:play_pal/features/auth/domain/repositories/auth_repository.dart';
import 'package:play_pal/features/auth/presentation/providers/auth_provider.dart';
import 'package:play_pal/core/errors/failures.dart';

class MockAuthRepository implements AuthRepository {
  @override
  Stream<AuthUser?> getAuthStateChanges() => Stream.value(null);

  @override
  Future<Either<Failure, AuthUser?>> getCurrentUser() async => const Right(null);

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
  }) async => const Right(null);

  @override
  Future<Either<Failure, AuthUser>> signUp({
    required String email,
    required String password,
  }) async {
    return const Left(AuthFailure('Mock signup'));
  }
}

void main() {
  testWidgets('App loads and displays login screen controls', (WidgetTester tester) async {
    // Build our app with mocked auth repository to avoid Supabase initialization error
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(MockAuthRepository()),
        ],
        child: const PlayPalApp(),
      ),
    );

    // Let the router redirect settle
    await tester.pumpAndSettle();

    // Verify that the login screen is displayed and contains the Log In button.
    expect(find.text('Log In'), findsOneWidget);
  });
}
