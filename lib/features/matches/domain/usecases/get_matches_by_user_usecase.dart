import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/match.dart';
import '../repositories/match_repository.dart';

/// Returns all matches created by or joined by [userId].
class GetMatchesByUserUseCase {
  final MatchRepository _repository;
  const GetMatchesByUserUseCase(this._repository);

  Future<Either<Failure, List<Match>>> call({required String userId}) {
    return _repository.getMatchesByUser(userId: userId);
  }
}
