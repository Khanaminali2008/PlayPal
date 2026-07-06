import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_sport.dart';
import '../repositories/profile_repository.dart';

/// Use case for adding a new sport to the current user's profile.
class AddUserSportUseCase {
  final ProfileRepository _repository;

  const AddUserSportUseCase(this._repository);

  Future<Either<Failure, UserSport>> call({required UserSport sport}) {
    return _repository.addUserSport(sport: sport);
  }
}
