import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Use case for verifying the user's current email confirmation status
/// directly against Supabase.
class CheckVerificationStatusUseCase {
  final AuthRepository _repository;

  const CheckVerificationStatusUseCase(this._repository);

  Future<Either<Failure, AuthUser?>> call() {
    return _repository.checkVerificationStatus();
  }
}
