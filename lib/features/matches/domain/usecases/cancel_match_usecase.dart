import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/match.dart';
import '../repositories/match_repository.dart';

/// Cancels a match (only callable by the organizer/creator).
class CancelMatchUseCase {
  final MatchRepository _repository;
  const CancelMatchUseCase(this._repository);

  Future<Either<Failure, Match>> call({required String matchId}) {
    return _repository.cancelMatch(matchId: matchId);
  }
}
