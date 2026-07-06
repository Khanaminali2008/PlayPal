import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/profile.dart';
import '../repositories/profile_repository.dart';

/// Use case for inserting or updating the current user's profile.
class UpsertProfileUseCase {
  final ProfileRepository _repository;

  const UpsertProfileUseCase(this._repository);

  Future<Either<Failure, Profile>> call({required Profile profile}) {
    return _repository.upsertProfile(profile: profile);
  }
}
