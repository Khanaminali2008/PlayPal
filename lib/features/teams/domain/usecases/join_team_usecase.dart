import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/team_member.dart';
import '../repositories/team_repository.dart';

/// Joins a team for [userId].
class JoinTeamUseCase {
  final TeamRepository _repository;
  const JoinTeamUseCase(this._repository);

  Future<Either<Failure, TeamMember>> call({
    required String teamId,
    required String userId,
  }) {
    return _repository.joinTeam(teamId: teamId, userId: userId);
  }
}
