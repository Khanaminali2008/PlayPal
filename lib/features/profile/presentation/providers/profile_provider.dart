import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../data/datasources/profile_remote_datasource.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/entities/profile.dart';
import '../../domain/entities/user_sport.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/add_user_sport_usecase.dart';
import '../../domain/usecases/get_profile_usecase.dart';
import '../../domain/usecases/get_user_sports_usecase.dart';
import '../../domain/usecases/update_user_sport_usecase.dart';
import '../../domain/usecases/upsert_profile_usecase.dart';

// ── Data layer ─────────────────────────────────────────────────────────────────

/// Provides the [ProfileRemoteDataSource] backed by SupabaseClient.
final profileRemoteDataSourceProvider =
    Provider<ProfileRemoteDataSource>((ref) {
  return ProfileRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

/// Provides the concrete [ProfileRepository] implementation.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(ref.watch(profileRemoteDataSourceProvider));
});

// ── Use-case providers ─────────────────────────────────────────────────────────

final getProfileUseCaseProvider = Provider<GetProfileUseCase>((ref) {
  return GetProfileUseCase(ref.watch(profileRepositoryProvider));
});

final upsertProfileUseCaseProvider = Provider<UpsertProfileUseCase>((ref) {
  return UpsertProfileUseCase(ref.watch(profileRepositoryProvider));
});

final getUserSportsUseCaseProvider = Provider<GetUserSportsUseCase>((ref) {
  return GetUserSportsUseCase(ref.watch(profileRepositoryProvider));
});

final addUserSportUseCaseProvider = Provider<AddUserSportUseCase>((ref) {
  return AddUserSportUseCase(ref.watch(profileRepositoryProvider));
});

final updateUserSportUseCaseProvider = Provider<UpdateUserSportUseCase>((ref) {
  return UpdateUserSportUseCase(ref.watch(profileRepositoryProvider));
});

// ── Profile state ──────────────────────────────────────────────────────────────

/// Fetches and caches the current user's [Profile].
///
/// Accepts the authenticated user ID as a parameter.
class ProfileNotifier extends AsyncNotifier<Profile?> {
  @override
  Future<Profile?> build() async {
    // Triggered on initial watch. userId is injected via profileProvider(userId).
    return null;
  }

  Future<void> loadProfile(String userId) async {
    state = const AsyncLoading();
    final result =
        await ref.read(getProfileUseCaseProvider).call(userId: userId);
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (profile) => AsyncData(profile),
    );
  }
}

final profileNotifierProvider =
    AsyncNotifierProvider<ProfileNotifier, Profile?>(ProfileNotifier.new);

// ── User sports state ──────────────────────────────────────────────────────────

/// Fetches and caches the current user's list of [UserSport]s.
class UserSportsNotifier extends AsyncNotifier<List<UserSport>> {
  @override
  Future<List<UserSport>> build() async {
    return [];
  }

  Future<void> loadSports(String userId) async {
    state = const AsyncLoading();
    final result =
        await ref.read(getUserSportsUseCaseProvider).call(userId: userId);
    state = result.fold(
      (failure) => AsyncError(failure.message, StackTrace.current),
      (sports) => AsyncData(sports),
    );
  }
}

final userSportsNotifierProvider =
    AsyncNotifierProvider<UserSportsNotifier, List<UserSport>>(
        UserSportsNotifier.new);

// ── Profile controller ─────────────────────────────────────────────────────────

/// Handles all profile and sport mutations.
///
/// State is `void`; callers check the `bool` return value.
/// Errors are stored as [AsyncError] and read from `.error`.
class ProfileController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  // ── Profile mutations ──────────────────────────────────────────────────────

  /// Upserts the profile and refreshes [profileNotifierProvider].
  Future<bool> saveProfile({required Profile profile}) async {
    state = const AsyncLoading();
    final result =
        await ref.read(upsertProfileUseCaseProvider).call(profile: profile);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (saved) {
        // Refresh the cached profile state.
        ref
            .read(profileNotifierProvider.notifier)
            .loadProfile(profile.id);
        state = const AsyncData(null);
        return true;
      },
    );
  }

  // ── Sport mutations ────────────────────────────────────────────────────────

  /// Adds a sport and refreshes [userSportsNotifierProvider].
  Future<bool> addSport({
    required UserSport sport,
  }) async {
    state = const AsyncLoading();
    final result =
        await ref.read(addUserSportUseCaseProvider).call(sport: sport);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        ref
            .read(userSportsNotifierProvider.notifier)
            .loadSports(sport.userId);
        state = const AsyncData(null);
        return true;
      },
    );
  }

  /// Updates a sport and refreshes [userSportsNotifierProvider].
  Future<bool> updateSport({
    required UserSport sport,
  }) async {
    state = const AsyncLoading();
    final result =
        await ref.read(updateUserSportUseCaseProvider).call(sport: sport);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        ref
            .read(userSportsNotifierProvider.notifier)
            .loadSports(sport.userId);
        state = const AsyncData(null);
        return true;
      },
    );
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, void>(ProfileController.new);
