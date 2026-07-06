import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/user_sport.dart';
import '../repositories/profile_repository.dart';

/// Use case for fetching all sports for a given user.
class GetUserSportsUseCase {
  final ProfileRepository _repository;

  const GetUserSportsUseCase(this._repository);

  Future<Either<Failure, List<UserSport>>> call({required String userId}) {
    return _repository.getUserSports(userId: userId);
  }
}
