import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/match.dart';
import '../entities/match_player.dart';
import '../entities/match_status.dart';

/// Abstract repository interface for match-related data operations.
abstract class MatchRepository {
  /// Returns all non-cancelled matches ordered by [scheduledAt] ascending.
  Future<Either<Failure, List<Match>>> getOpenMatches();

  /// Returns all matches created by [userId] or in which [userId] is a player.
  Future<Either<Failure, List<Match>>> getMatchesByUser({
    required String userId,
  });

  /// Returns a single match by [matchId].
  Future<Either<Failure, Match>> getMatchById({
    required String matchId,
  });

  /// Returns the active player list for [matchId].
  Future<Either<Failure, List<MatchPlayer>>> getMatchPlayers({
    required String matchId,
  });

  /// Creates a new match and auto-enrolls [createdBy] as the organizer.
  Future<Either<Failure, Match>> createMatch({
    required String createdBy,
    required String title,
    required String sport,
    required DateTime scheduledAt,
    required int maxPlayers,
    String? venueId,
    String? description,
    String? locationNote,
  });

  /// Joins a match by inserting a player row for [userId].
  ///
  /// Automatically transitions the match status to [MatchStatus.full]
  /// when [currentPlayerCount] reaches [maxPlayers].
  Future<Either<Failure, MatchPlayer>> joinMatch({
    required String matchId,
    required String userId,
  });

  /// Soft-leaves a match by setting the player row status to 'left'.
  ///
  /// Re-opens the match to [MatchStatus.open] if it was [MatchStatus.full].
  Future<Either<Failure, void>> leaveMatch({
    required String matchId,
    required String userId,
  });

  /// Cancels a match (creator only). Sets status to [MatchStatus.cancelled].
  Future<Either<Failure, Match>> cancelMatch({
    required String matchId,
  });
}
