import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers/supabase_provider.dart';
import '../../data/datasources/team_remote_datasource.dart';
import '../../data/repositories/team_repository_impl.dart';
import '../../domain/entities/team.dart';
import '../../domain/entities/team_member.dart';
import '../../domain/repositories/team_repository.dart';
import '../../domain/usecases/create_team_usecase.dart';
import '../../domain/usecases/get_all_teams_usecase.dart';
import '../../domain/usecases/get_team_by_id_usecase.dart';
import '../../domain/usecases/get_team_members_usecase.dart';
import '../../domain/usecases/get_teams_by_user_usecase.dart';
import '../../domain/usecases/join_team_usecase.dart';
import '../../domain/usecases/leave_team_usecase.dart';

// ── Data layer ──────────────────────────────────────────────────────────────

final teamRemoteDataSourceProvider =
    Provider<TeamRemoteDataSource>((ref) {
  return TeamRemoteDataSourceImpl(ref.watch(supabaseClientProvider));
});

final teamRepositoryProvider = Provider<TeamRepository>((ref) {
  return TeamRepositoryImpl(ref.watch(teamRemoteDataSourceProvider));
});

// ── Use-case providers ──────────────────────────────────────────────────────

final getAllTeamsUseCaseProvider = Provider<GetAllTeamsUseCase>((ref) {
  return GetAllTeamsUseCase(ref.watch(teamRepositoryProvider));
});

final getTeamsByUserUseCaseProvider =
    Provider<GetTeamsByUserUseCase>((ref) {
  return GetTeamsByUserUseCase(ref.watch(teamRepositoryProvider));
});

final getTeamByIdUseCaseProvider = Provider<GetTeamByIdUseCase>((ref) {
  return GetTeamByIdUseCase(ref.watch(teamRepositoryProvider));
});

final getTeamMembersUseCaseProvider =
    Provider<GetTeamMembersUseCase>((ref) {
  return GetTeamMembersUseCase(ref.watch(teamRepositoryProvider));
});

final createTeamUseCaseProvider = Provider<CreateTeamUseCase>((ref) {
  return CreateTeamUseCase(ref.watch(teamRepositoryProvider));
});

final joinTeamUseCaseProvider = Provider<JoinTeamUseCase>((ref) {
  return JoinTeamUseCase(ref.watch(teamRepositoryProvider));
});

final leaveTeamUseCaseProvider = Provider<LeaveTeamUseCase>((ref) {
  return LeaveTeamUseCase(ref.watch(teamRepositoryProvider));
});

// ── Query providers ─────────────────────────────────────────────────────────

/// All teams, ordered by name. Refreshed on invalidation.
final allTeamsProvider = FutureProvider<List<Team>>((ref) async {
  final result = await ref.watch(getAllTeamsUseCaseProvider).call();
  return result.fold(
    (failure) => throw Exception(failure.message),
    (teams) => teams,
  );
});

/// Teams created by or joined by [userId].
final userTeamsProvider =
    FutureProvider.family<List<Team>, String>((ref, userId) async {
  final result =
      await ref.watch(getTeamsByUserUseCaseProvider).call(userId: userId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (teams) => teams,
  );
});

/// Single team detail, keyed by [teamId].
final teamDetailProvider =
    FutureProvider.family<Team, String>((ref, teamId) async {
  final result =
      await ref.watch(getTeamByIdUseCaseProvider).call(teamId: teamId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (team) => team,
  );
});

/// Active members for a team, keyed by [teamId].
final teamMembersProvider =
    FutureProvider.family<List<TeamMember>, String>((ref, teamId) async {
  final result = await ref
      .watch(getTeamMembersUseCaseProvider)
      .call(teamId: teamId);
  return result.fold(
    (failure) => throw Exception(failure.message),
    (members) => members,
  );
});

// ── Team controller ─────────────────────────────────────────────────────────

/// Handles create, join, and leave mutations.
///
/// State is `void`; callers inspect the return value for success/failure.
/// Affected providers are invalidated after each mutation.
class TeamController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  /// Creates a new team, auto-enrolling [createdBy] as captain.
  ///
  /// Returns the created [Team] on success, or `null` on failure.
  Future<Team?> create({
    required String createdBy,
    required String name,
    required String sport,
    required int maxMembers,
    bool isOpen = true,
    String? description,
    String? city,
  }) async {
    state = const AsyncLoading();
    final result = await ref.read(createTeamUseCaseProvider).call(
          createdBy: createdBy,
          name: name,
          sport: sport,
          maxMembers: maxMembers,
          isOpen: isOpen,
          description: description,
          city: city,
        );

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return null;
      },
      (team) {
        state = const AsyncData(null);
        ref.invalidate(allTeamsProvider);
        ref.invalidate(userTeamsProvider);
        return team;
      },
    );
  }

  /// Joins a team for [userId].
  ///
  /// Returns the created [TeamMember] on success, or `null` on failure.
  Future<TeamMember?> join({
    required String teamId,
    required String userId,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(joinTeamUseCaseProvider)
        .call(teamId: teamId, userId: userId);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return null;
      },
      (member) {
        state = const AsyncData(null);
        ref.invalidate(allTeamsProvider);
        ref.invalidate(userTeamsProvider);
        ref.invalidate(teamDetailProvider(teamId));
        ref.invalidate(teamMembersProvider(teamId));
        return member;
      },
    );
  }

  /// Leaves a team for [userId].
  ///
  /// Returns `true` on success, `false` on failure.
  Future<bool> leave({
    required String teamId,
    required String userId,
  }) async {
    state = const AsyncLoading();
    final result = await ref
        .read(leaveTeamUseCaseProvider)
        .call(teamId: teamId, userId: userId);

    return result.fold(
      (failure) {
        state = AsyncError(failure.message, StackTrace.current);
        return false;
      },
      (_) {
        state = const AsyncData(null);
        ref.invalidate(allTeamsProvider);
        ref.invalidate(userTeamsProvider);
        ref.invalidate(teamDetailProvider(teamId));
        ref.invalidate(teamMembersProvider(teamId));
        return true;
      },
    );
  }
}

final teamControllerProvider =
    AsyncNotifierProvider<TeamController, void>(TeamController.new);
