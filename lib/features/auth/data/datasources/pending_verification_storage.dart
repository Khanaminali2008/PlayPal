import '../../../../app/constants.dart';
import '../../../../core/storage/secure_storage.dart';
import '../../domain/entities/pending_verification.dart';

/// Persists non-sensitive pending registration details (email + full name)
/// in encrypted platform storage ([SecureStorage]) so that if a user closes
/// the app while checking their inbox, PlayPal can resume the verification
/// screen and pre-fill their name during onboarding.
///
/// Passwords are NEVER persisted.
abstract class PendingVerificationStorage {
  Future<void> save(PendingVerification pending);
  Future<PendingVerification?> read();
  Future<void> clear();
}

class PendingVerificationStorageImpl implements PendingVerificationStorage {
  final SecureStorage _storage;

  PendingVerificationStorageImpl(this._storage);

  @override
  Future<void> save(PendingVerification pending) async {
    try {
      await _storage.write(
        AppConstants.pendingVerificationEmailKey,
        pending.email.trim(),
      );
      final name = pending.fullName?.trim();
      if (name != null && name.isNotEmpty) {
        await _storage.write(AppConstants.pendingVerificationNameKey, name);
      } else {
        await _storage.delete(AppConstants.pendingVerificationNameKey);
      }
    } catch (_) {
      // Non-fatal: Supabase user_metadata still holds full_name on the server.
    }
  }

  @override
  Future<PendingVerification?> read() async {
    try {
      final email =
          await _storage.read(AppConstants.pendingVerificationEmailKey);
      if (email == null || email.trim().isEmpty) return null;
      final fullName =
          await _storage.read(AppConstants.pendingVerificationNameKey);
      return PendingVerification(
        email: email.trim(),
        fullName: fullName?.trim().isNotEmpty == true ? fullName!.trim() : null,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _storage.delete(AppConstants.pendingVerificationEmailKey);
      await _storage.delete(AppConstants.pendingVerificationNameKey);
    } catch (_) {
      // Ignore secure-storage cleanup failures on unsupported test platforms.
    }
  }
}
