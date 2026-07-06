import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/team.dart';
import '../entities/team_member.dart';

/// Abstract repository interface for team-related data operations.
abstract class TeamRepository {
  /// Returns all teams, ordered by name.
  Future<Either<Failure, List<Team>>> getAllTeams();

  /// Returns all teams created by or joined by [userId].
  Future<Either<Failure, List<Team>>> getTeamsByUser({
    required String userId,
  });

  /// Returns a single team by [teamId].
  Future<Either<Failure, Team>> getTeamById({
    required String teamId,
  });

  /// Returns the active member list for [teamId].
  Future<Either<Failure, List<TeamMember>>> getTeamMembers({
    required String teamId,
  });

  /// Creates a new team and auto-enrolls [createdBy] as the captain.
  Future<Either<Failure, Team>> createTeam({
    required String createdBy,
    required String name,
    required String sport,
    required int maxMembers,
    bool isOpen,
    String? description,
    String? city,
  });

  /// Joins a team by inserting a member row for [userId].
  Future<Either<Failure, TeamMember>> joinTeam({
    required String teamId,
    required String userId,
  });

  /// Soft-leaves a team — sets the member row status to 'left'.
  Future<Either<Failure, void>> leaveTeam({
    required String teamId,
    required String userId,
  });
}
