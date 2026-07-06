import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

/// Use case for listening to authentication state change streams.
class GetAuthStateChangesUseCase {
  final AuthRepository _repository;

  const GetAuthStateChangesUseCase(this._repository);

  Stream<AuthUser?> call() {
    return _repository.getAuthStateChanges();
  }
}
