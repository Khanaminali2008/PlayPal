import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/match.dart';
import '../repositories/match_repository.dart';

/// Returns a single [Match] by its [matchId].
class GetMatchByIdUseCase {
  final MatchRepository _repository;
  const GetMatchByIdUseCase(this._repository);

  Future<Either<Failure, Match>> call({required String matchId}) {
    return _repository.getMatchById(matchId: matchId);
  }
}
