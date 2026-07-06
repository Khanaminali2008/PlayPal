import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_sport.dart';
import '../repositories/profile_repository.dart';

/// Use case for updating an existing sport on the current user's profile.
class UpdateUserSportUseCase {
  final ProfileRepository _repository;

  const UpdateUserSportUseCase(this._repository);

  Future<Either<Failure, UserSport>> call({required UserSport sport}) {
    return _repository.updateUserSport(sport: sport);
  }
}
