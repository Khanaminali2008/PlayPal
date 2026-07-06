import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/profile.dart';
import '../entities/user_sport.dart';

/// Abstract repository interface for profile operations.
abstract class ProfileRepository {
  /// Fetches the profile for [userId]. Returns [null] if no profile exists yet.
  Future<Either<Failure, Profile?>> getProfile({required String userId});

  /// Inserts or updates the profile row for [profile.id].
  Future<Either<Failure, Profile>> upsertProfile({required Profile profile});

  /// Returns all sports associated with [userId].
  Future<Either<Failure, List<UserSport>>> getUserSports({
    required String userId,
  });

  /// Inserts a new [UserSport] row.
  Future<Either<Failure, UserSport>> addUserSport({
    required UserSport sport,
  });

  /// Updates an existing [UserSport] identified by [sport.id].
  Future<Either<Failure, UserSport>> updateUserSport({
    required UserSport sport,
  });

  /// Deletes the [UserSport] with [sportId].
  Future<Either<Failure, void>> deleteUserSport({required String sportId});
}
