import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/match_player.dart';
import '../repositories/match_repository.dart';

/// Joins a match, inserting a player row for [userId].
class JoinMatchUseCase {
  final MatchRepository _repository;
  const JoinMatchUseCase(this._repository);

  Future<Either<Failure, MatchPlayer>> call({
    required String matchId,
    required String userId,
  }) {
    return _repository.joinMatch(matchId: matchId, userId: userId);
  }
}
