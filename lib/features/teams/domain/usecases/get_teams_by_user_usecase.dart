import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/team.dart';
import '../repositories/team_repository.dart';

/// Returns all teams created by or joined by [userId].
class GetTeamsByUserUseCase {
  final TeamRepository _repository;
  const GetTeamsByUserUseCase(this._repository);

  Future<Either<Failure, List<Team>>> call({required String userId}) {
    return _repository.getTeamsByUser(userId: userId);
  }
}
