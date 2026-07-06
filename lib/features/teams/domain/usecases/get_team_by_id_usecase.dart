import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/team.dart';
import '../repositories/team_repository.dart';

/// Returns a single [Team] by its [teamId].
class GetTeamByIdUseCase {
  final TeamRepository _repository;
  const GetTeamByIdUseCase(this._repository);

  Future<Either<Failure, Team>> call({required String teamId}) {
    return _repository.getTeamById(teamId: teamId);
  }
}
