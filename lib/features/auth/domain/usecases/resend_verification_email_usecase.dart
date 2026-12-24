import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

/// Use case for resending the Supabase signup verification email.
class ResendVerificationEmailUseCase {
  final AuthRepository _repository;

  const ResendVerificationEmailUseCase(this._repository);

  Future<Either<Failure, void>> call({required String email}) {
    return _repository.resendVerificationEmail(email: email);
  }
}
