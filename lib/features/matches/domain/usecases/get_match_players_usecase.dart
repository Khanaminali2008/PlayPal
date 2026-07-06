import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/match_player.dart';
import '../repositories/match_repository.dart';

/// Returns the active player list for the given [matchId].
class GetMatchPlayersUseCase {
  final MatchRepository _repository;
  const GetMatchPlayersUseCase(this._repository);

  Future<Either<Failure, List<MatchPlayer>>> call({required String matchId}) {
    return _repository.getMatchPlayers(matchId: matchId);
  }
}
