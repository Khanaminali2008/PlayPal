import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/errors/failures.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/match_player.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_remote_datasource.dart';

/// Concrete implementation of [MatchRepository] with Supabase error mapping.
class MatchRepositoryImpl implements MatchRepository {
  final MatchRemoteDataSource _remoteDataSource;

  MatchRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<Match>>> getOpenMatches() async {
    try {
      final models = await _remoteDataSource.getOpenMatches();
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Match>>> getMatchesByUser({
    required String userId,
  }) async {
    try {
      final models =
          await _remoteDataSource.getMatchesByUser(userId: userId);
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Match>> getMatchById({
    required String matchId,
  }) async {
    try {
      final model =
          await _remoteDataSource.getMatchById(matchId: matchId);
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<MatchPlayer>>> getMatchPlayers({
    required String matchId,
  }) async {
    try {
      final models =
          await _remoteDataSource.getMatchPlayers(matchId: matchId);
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Match>> createMatch({
    required String createdBy,
    required String title,
    required String sport,
    required DateTime scheduledAt,
    required int maxPlayers,
    String? venueId,
    String? description,
    String? locationNote,
  }) async {
    try {
      final model = await _remoteDataSource.createMatch(
        createdBy: createdBy,
        title: title,
        sport: sport,
        scheduledAt: scheduledAt,
        maxPlayers: maxPlayers,
        venueId: venueId,
        description: description,
        locationNote: locationNote,
      );
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, MatchPlayer>> joinMatch({
    required String matchId,
    required String userId,
  }) async {
    try {
      final model = await _remoteDataSource.joinMatch(
        matchId: matchId,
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
  Future<Either<Failure, void>> leaveMatch({
    required String matchId,
    required String userId,
  }) async {
    try {
      await _remoteDataSource.leaveMatch(
        matchId: matchId,
        userId: userId,
      );
      return const Right(null);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Match>> cancelMatch({
    required String matchId,
  }) async {
    try {
      final model =
          await _remoteDataSource.cancelMatch(matchId: matchId);
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
