import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/errors/failures.dart';
import '../../domain/entities/team.dart';
import '../../domain/entities/team_member.dart';
import '../../domain/repositories/team_repository.dart';
import '../datasources/team_remote_datasource.dart';

/// Concrete implementation of [TeamRepository] with Supabase error mapping.
class TeamRepositoryImpl implements TeamRepository {
  final TeamRemoteDataSource _remoteDataSource;

  TeamRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<Team>>> getAllTeams() async {
    try {
      final models = await _remoteDataSource.getAllTeams();
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Team>>> getTeamsByUser({
    required String userId,
  }) async {
    try {
      final models =
          await _remoteDataSource.getTeamsByUser(userId: userId);
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Team>> getTeamById({
    required String teamId,
  }) async {
    try {
      final model =
          await _remoteDataSource.getTeamById(teamId: teamId);
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TeamMember>>> getTeamMembers({
    required String teamId,
  }) async {
    try {
      final models =
          await _remoteDataSource.getTeamMembers(teamId: teamId);
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Team>> createTeam({
    required String createdBy,
    required String name,
    required String sport,
    required int maxMembers,
    bool isOpen = true,
    String? description,
    String? city,
  }) async {
    try {
      final model = await _remoteDataSource.createTeam(
        createdBy: createdBy,
        name: name,
        sport: sport,
        maxMembers: maxMembers,
        isOpen: isOpen,
        description: description,
        city: city,
      );
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TeamMember>> joinTeam({
    required String teamId,
    required String userId,
  }) async {
    try {
      final model = await _remoteDataSource.joinTeam(
        teamId: teamId,
        userId: userId,
      );
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> leaveTeam({
    required String teamId,
    required String userId,
  }) async {
    try {
      await _remoteDataSource.leaveTeam(teamId: teamId, userId: userId);
      return const Right(null);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
