import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/team_repository.dart';

/// Leaves a team by soft-updating the member row to status 'left'.
class LeaveTeamUseCase {
  final TeamRepository _repository;
  const LeaveTeamUseCase(this._repository);

  Future<Either<Failure, void>> call({
    required String teamId,
    required String userId,
  }) {
    return _repository.leaveTeam(teamId: teamId, userId: userId);
  }
}
