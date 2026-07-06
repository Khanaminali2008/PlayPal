import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/match.dart';
import '../repositories/match_repository.dart';

/// Returns all non-cancelled matches, ordered by [scheduledAt] ascending.
class GetOpenMatchesUseCase {
  final MatchRepository _repository;
  const GetOpenMatchesUseCase(this._repository);

  Future<Either<Failure, List<Match>>> call() {
    return _repository.getOpenMatches();
  }
}
