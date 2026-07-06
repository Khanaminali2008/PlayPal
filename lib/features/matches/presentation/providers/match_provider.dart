import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../data/datasources/match_remote_datasource.dart';
import '../../data/repositories/match_repository_impl.dart';
import '../../domain/entities/match.dart';
import '../../domain/entities/match_player.dart';
import '../../domain/repositories/match_repository.dart';
import '../../domain/usecases/cancel_match_usecase.dart';
import '../../domain/usecases/create_match_usecase.dart';
import '../../domain/usecases/get_match_by_id_usecase.dart';
import '../../domain/usecases/get_match_players_usecase.dart';
import '../../domain/usecases/get_matches_by_user_usecase.dart';
import '../../domain/usecases/get_open_matches_usecase.dart';
import '../../domain/usecases/join_match_usecase.dart';
import '../../domain/usecases/leave_match_usecase.dart';

// ── Data layer ──────────────────────────────────────────────────────────────

final matchRemoteDataSourceProvider =
    Provider<MatchRemoteDataSource>((ref) {
  return MatchRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

final matchRepositoryProvider = Provider<MatchRepository>((ref) {
  return MatchRepositoryImpl(ref.watch(matchRemoteDataSourceProvider));
});

// ── Use-case providers ──────────────────────────────────────────────────────

final getOpenMatchesUseCaseProvider =
    Provider<GetOpenMatchesUseCase>((ref) {
  return GetOpenMatchesUseCase(ref.watch(matchRepositoryProvider));
});

final getMatchesByUserUseCaseProvider =
    Provider<GetMatchesByUserUseCase>((ref) {
  return GetMatchesByUserUseCase(ref.watch(matchRepositoryProvider));
});

final getMatchByIdUseCaseProvider = Provider<GetMatchByIdUseCase>((ref) {
  return GetMatchByIdUseCase(ref.watch(matchRepositoryProvider));
});

final getMatchPlayersUseCaseProvider =
    Provider<GetMatchPlayersUseCase>((ref) {
  return GetMatchPlayersUseCase(ref.watch(matchRepositoryProvider));
});

final createMatchUseCaseProvider = Provider<CreateMatchUseCase>((ref) {
  return CreateMatchUseCase(ref.watch(matchRepositoryProvider));
});

final joinMatchUseCaseProvider = Provider<JoinMatchUseCase>((ref) {
  return JoinMatchUseCase(ref.watch(matchRepositoryProvider));
});

final leaveMatchUseCaseProvider = Provider<LeaveMatchUseCase>((ref) {
  return LeaveMatchUseCase(ref.watch(matchRepositoryProvider));
});

final cancelMatchUseCaseProvider = Provider<CancelMatchUseCase>((ref) {
  return CancelMatchUseCase(ref.watch(matchRepositoryProvider));
});

// ── Query providers ─────────────────────────────────────────────────────────

/// All open/full matches, refreshed on invalidation.
final openMatchesProvider = FutureProvider<List<Match>>((ref) async {
  final result = await ref.watch(getOpenMatchesUseCaseProvider).call();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (matches) => matches,
  );
});

/// Matches created by or joined by [userId].
final userMatchesProvider =
    FutureProvider.family<List<Match>, String>((ref, userId) async {
  final result = await ref
      .watch(getMatchesByUserUseCaseProvider)
      .call(userId: userId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (matches) => matches,
  );
});

/// Single match detail, keyed by [matchId].
final matchDetailProvider =
    FutureProvider.family<Match, String>((ref, matchId) async {
  final result =
      await ref.watch(getMatchByIdUseCaseProvider).call(matchId: matchId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (match) => match,
  );
});

/// Active players for a match, keyed by [matchId].
final matchPlayersProvider =
    FutureProvider.family<List<MatchPlayer>, String>((ref, matchId) async {
  final result = await ref
      .watch(getMatchPlayersUseCaseProvider)
      .call(matchId: matchId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (players) => players,
  );
});

// ── Match controller ────────────────────────────────────────────────────────

/// Handles create, join, leave, and cancel mutations.
///
/// State is `void`; callers inspect the return value or watch for errors.
/// Providers are invalidated after each mutation so the UI refreshes.
class MatchController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Creates a new match, auto-enrolling the creator.
  ///
  /// Returns the created [Match] on success, or `null` on failure.
  Future<Match?> create({
    required String createdBy,
    required String title,
    required String sport,
    required DateTime scheduledAt,
    required int maxPlayers,
    String? venueId,
    String? description,
    String? locationNote,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(createMatchUseCaseProvider).call(
          createdBy: createdBy,
          title: title,
          sport: sport,
          scheduledAt: scheduledAt,
          maxPlayers: maxPlayers,
          venueId: venueId,
          description: description,
          locationNote: locationNote,
        );

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return null;
      },
      (match) {
        state = const AsyncData(null);
        ref.invalidate(openMatchesProvider);
        ref.invalidate(userMatchesProvider);
        return match;
      },
    );
  }

  /// Joins a match for [userId].
  ///
  /// Returns the created [MatchPlayer] on success, or `null` on failure.
  Future<MatchPlayer?> join({
    required String matchId,
    required String userId,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(joinMatchUseCaseProvider)
        .call(matchId: matchId, userId: userId);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return null;
      },
      (player) {
        state = const AsyncData(null);
        ref.invalidate(openMatchesProvider);
        ref.invalidate(userMatchesProvider);
        ref.invalidate(matchDetailProvider(matchId));
        ref.invalidate(matchPlayersProvider(matchId));
        return player;
      },
    );
  }

  /// Leaves a match for [userId].
  ///
  /// Returns `true` on success, `false` on failure.
  Future<bool> leave({
    required String matchId,
    required String userId,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(leaveMatchUseCaseProvider)
        .call(matchId: matchId, userId: userId);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        ref.invalidate(openMatchesProvider);
        ref.invalidate(userMatchesProvider);
        ref.invalidate(matchDetailProvider(matchId));
        ref.invalidate(matchPlayersProvider(matchId));
        return true;
      },
    );
  }

  /// Cancels a match (organizer only).
  ///
  /// Returns `true` on success, `false` on failure.
  Future<bool> cancel({required String matchId}) async {
    state = const AsyncLoading();
    final result = await ref
        .read(cancelMatchUseCaseProvider)
        .call(matchId: matchId);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        ref.invalidate(openMatchesProvider);
        ref.invalidate(userMatchesProvider);
        ref.invalidate(matchDetailProvider(matchId));
        return true;
      },
    );
  }
}

final matchControllerProvider =
    AsyncNotifierProvider<MatchController, void>(MatchController.new);
