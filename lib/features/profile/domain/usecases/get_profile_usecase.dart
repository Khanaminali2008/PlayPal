import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

/// Use case for retrieving the current user's profile.
class GetProfileUseCase {
  final ProfileRepository _repository;

  const GetProfileUseCase(this._repository);

  Future<Either<Failure, Profile?>> call({required String userId}) {
    return _repository.getProfile(userId: userId);
  }
}
