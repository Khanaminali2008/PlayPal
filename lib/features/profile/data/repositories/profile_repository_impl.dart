import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/errors/failures.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/user_sport.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';
import '../models/profile_model.dart';
import '../models/user_sport_model.dart';

/// Concrete implementation of [ProfileRepository] with Supabase error mapping.
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _remoteDataSource;

  ProfileRepositoryImpl(this._remoteDataSource);

  // ── profile ─────────────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, Profile?>> getProfile({
    required String userId,
  }) async {
    try {
      final model = await _remoteDataSource.getProfile(userId: userId);
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Profile>> upsertProfile({
    required Profile profile,
  }) async {
    try {
      final model = await _remoteDataSource.upsertProfile(
        profile: ProfileModel.fromEntity(profile),
      );
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ── sports ───────────────────────────────────────────────────────────────────

  @override
  Future<Either<Failure, List<UserSport>>> getUserSports({
    required String userId,
  }) async {
    try {
      final models = await _remoteDataSource.getUserSports(userId: userId);
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserSport>> addUserSport({
    required UserSport sport,
  }) async {
    try {
      final model = await _remoteDataSource.addUserSport(
        sport: UserSportModel.fromEntity(sport),
      );
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserSport>> updateUserSport({
    required UserSport sport,
  }) async {
    try {
      final model = await _remoteDataSource.updateUserSport(
        sport: UserSportModel.fromEntity(sport),
      );
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteUserSport({
    required String sportId,
  }) async {
    try {
      await _remoteDataSource.deleteUserSport(sportId: sportId);
      return const Right(null);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
