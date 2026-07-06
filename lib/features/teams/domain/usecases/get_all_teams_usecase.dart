import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/team.dart';
import '../repositories/team_repository.dart';

/// Returns all teams ordered by name.
class GetAllTeamsUseCase {
  final TeamRepository _repository;
  const GetAllTeamsUseCase(this._repository);

  Future<Either<Failure, List<Team>>> call() {
    return _repository.getAllTeams();
  }
}
