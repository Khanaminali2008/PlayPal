import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/match_repository.dart';

/// Leaves a match by soft-deleting the player row (sets status to 'left').
class LeaveMatchUseCase {
  final MatchRepository _repository;
  const LeaveMatchUseCase(this._repository);

  Future<Either<Failure, void>> call({
    required String matchId,
    required String userId,
  }) {
    return _repository.leaveMatch(matchId: matchId, userId: userId);
  }
}
