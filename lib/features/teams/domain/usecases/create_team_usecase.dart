import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/team.dart';
import '../repositories/team_repository.dart';

/// Creates a new team and auto-enrolls [createdBy] as the captain.
class CreateTeamUseCase {
  final TeamRepository _repository;
  const CreateTeamUseCase(this._repository);

  Future<Either<Failure, Team>> call({
    required String createdBy,
    required String name,
    required String sport,
    required int maxMembers,
    bool isOpen = true,
    String? description,
    String? city,
  }) {
    return _repository.createTeam(
      createdBy: createdBy,
      name: name,
      sport: sport,
      maxMembers: maxMembers,
      isOpen: isOpen,
      description: description,
      city: city,
    );
  }
}
