import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/errors/failures.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/sign_up_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';
import '../mappers/auth_error_mapper.dart';

/// Concrete implementation of [AuthRepository] handling error mapping.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, SignUpResult>> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final result = await _remoteDataSource.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
      return Right(
        SignUpResult(
          user: _mapToDomain(result.user),
          requiresEmailVerification: result.requiresEmailVerification,
        ),
      );
    } catch (e) {
      return Left(AuthErrorMapper.mapException(e));
    }
  }

  @override
  Future<Either<Failure, AuthUser>> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _remoteDataSource.login(
        email: email,
        password: password,
      );
      return Right(_mapToDomain(user));
    } catch (e) {
      return Left(AuthErrorMapper.mapException(e));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _remoteDataSource.logout();
      return const Right(null);
    } catch (e) {
      return Left(AuthErrorMapper.mapException(e));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required String email,
  }) async {
    try {
      await _remoteDataSource.resetPassword(email: email);
      return const Right(null);
    } catch (e) {
      return Left(AuthErrorMapper.mapException(e));
    }
  }

  @override
  Future<Either<Failure, void>> resendVerificationEmail({
    required String email,
  }) async {
    try {
      await _remoteDataSource.resendVerificationEmail(email: email);
      return const Right(null);
    } catch (e) {
      return Left(AuthErrorMapper.mapException(e));
    }
  }

  @override
  Future<Either<Failure, AuthUser?>> checkVerificationStatus() async {
    try {
      final user = await _remoteDataSource.checkVerificationStatus();
      if (user == null) return const Right(null);
      return Right(_mapToDomain(user));
    } catch (e) {
      return Left(AuthErrorMapper.mapException(e));
    }
  }

  @override
  Future<Either<Failure, AuthUser?>> getCurrentUser() async {
    try {
      final user = await _remoteDataSource.getCurrentUser();
      if (user == null) return const Right(null);
      return Right(_mapToDomain(user));
    } catch (e) {
      return Left(AuthErrorMapper.mapException(e));
    }
  }

  @override
  Stream<AuthUser?> getAuthStateChanges() {
    return _remoteDataSource.getAuthStateChanges().map((user) {
      if (user == null) return null;
      return _mapToDomain(user);
    });
  }

  @override
  Stream<String> getAuthCallbackErrors() {
    return _remoteDataSource.getAuthCallbackErrors();
  }

  @override
  Future<void> ensureLegacyUserRecord({
    required String userId,
    String? email,
    String? fullName,
  }) {
    return _remoteDataSource.ensureLegacyUserRecord(
      userId: userId,
      email: email,
      fullName: fullName,
    );
  }

  AuthUser _mapToDomain(supabase.User user) {
    final confirmedRaw = user.emailConfirmedAt;
    final confirmedAt =
        confirmedRaw != null ? DateTime.tryParse(confirmedRaw) : null;
    final rawFullName = user.userMetadata?['full_name'];
    final fullName = rawFullName is String && rawFullName.trim().isNotEmpty
        ? rawFullName.trim()
        : null;

    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      fullName: fullName,
      isEmailVerified: confirmedRaw != null && confirmedRaw.isNotEmpty,
      emailConfirmedAt: confirmedAt,
    );
  }
}
