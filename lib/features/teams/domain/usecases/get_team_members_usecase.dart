import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/team_member.dart';
import '../repositories/team_repository.dart';

/// Returns the active member list for the given [teamId].
class GetTeamMembersUseCase {
  final TeamRepository _repository;
  const GetTeamMembersUseCase(this._repository);

  Future<Either<Failure, List<TeamMember>>> call({required String teamId}) {
    return _repository.getTeamMembers(teamId: teamId);
  }
}
