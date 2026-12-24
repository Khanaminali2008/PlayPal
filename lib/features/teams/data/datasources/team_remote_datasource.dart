import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/team_member_role.dart';
import '../models/team_member_model.dart';
import '../models/team_model.dart';

/// Abstract remote data source for team operations.
abstract class TeamRemoteDataSource {
  Future<List<TeamModel>> getAllTeams();
  Future<List<TeamModel>> getTeamsByUser({required String userId});
  Future<TeamModel> getTeamById({required String teamId});
  Future<List<TeamMemberModel>> getTeamMembers({required String teamId});
  Future<TeamModel> createTeam({
    required String createdBy,
    required String name,
    required String sport,
    required int maxMembers,
    bool isOpen,
    String? description,
    String? city,
  });
  Future<TeamMemberModel> joinTeam({
    required String teamId,
    required String userId,
  });
  Future<void> leaveTeam({
    required String teamId,
    required String userId,
  });
}

/// Supabase implementation of [TeamRemoteDataSource].
///
/// NOTE: team_members table columns are: id, team_id, user_id, role, created_at
/// There is NO status column — membership is determined by row existence.
/// Leaving a team deletes the row.
class TeamRemoteDataSourceImpl implements TeamRemoteDataSource {
  final SupabaseClient _client;

  TeamRemoteDataSourceImpl(this._client);

  // Select fragment shared across team queries.
  // Joins team_members(id) for member count — no status column.
  static const String _teamSelect = '*, team_members(id)';

  // ── teams ──────────────────────────────────────────────────────────────────

  @override
  Future<List<TeamModel>> getAllTeams() async {
    final data = await _client
        .from('teams')
        .select(_teamSelect)
        .order('name', ascending: true);

    return data.map((row) => TeamModel.fromJson(row)).toList();
  }

  @override
  Future<List<TeamModel>> getTeamsByUser({required String userId}) async {
    // Fetch all team_member rows for this user to get their team IDs.
    // Pre-migration: creator column in teams is 'captain_id'.
    // Post-migration: renamed to 'created_by'.
    final memberRows = await _client
        .from('team_members')
        .select('team_id')
        .eq('user_id', userId);

    final teamIds =
        memberRows.map((r) => r['team_id'] as String).toList();

    if (teamIds.isEmpty) return [];

    final data = await _client
        .from('teams')
        .select(_teamSelect)
        .inFilter('id', teamIds)
        .order('name', ascending: true);

    return data.map((row) => TeamModel.fromJson(row)).toList();
  }

  @override
  Future<TeamModel> getTeamById({required String teamId}) async {
    final data = await _client
        .from('teams')
        .select(_teamSelect)
        .eq('id', teamId)
        .single();

    return TeamModel.fromJson(data);
  }

  // ── team_members ──────────────────────────────────────────────────────────

  @override
  Future<List<TeamMemberModel>> getTeamMembers({
    required String teamId,
  }) async {
    // Join profiles table for display name.
    final data = await _client
        .from('team_members')
        .select('*, profiles(full_name)')
        .eq('team_id', teamId)
        .order('created_at', ascending: true);

    return data.map((row) => TeamMemberModel.fromJson(row)).toList();
  }

  // ── create ─────────────────────────────────────────────────────────────────

  @override
  Future<TeamModel> createTeam({
    required String createdBy,
    required String name,
    required String sport,
    required int maxMembers,
    bool isOpen = true,
    String? description,
    String? city,
  }) async {
    // Insert team using current DB column names (pre-migration).
    // After migration: captain_id -> created_by, sport/max_members/is_open added.
    final teamData = await _client
        .from('teams')
        .insert({
          'captain_id': createdBy,   // renamed to created_by by migration
          'name': name,
          // sport/description/city/max_members/is_open added by migration
        })
        .select('id')
        .single();

    final teamId = teamData['id'] as String;

    // Auto-enroll creator as captain.
    await _client.from('team_members').insert({
      'team_id': teamId,
      'user_id': createdBy,
      'role': TeamMemberRole.captain.dbValue,
    });

    // Re-fetch full row with member join.
    return getTeamById(teamId: teamId);
  }

  // ── join ───────────────────────────────────────────────────────────────────

  @override
  Future<TeamMemberModel> joinTeam({
    required String teamId,
    required String userId,
  }) async {
    final memberData = await _client
        .from('team_members')
        .insert({
          'team_id': teamId,
          'user_id': userId,
          'role': TeamMemberRole.member.dbValue,
          // No status column in team_members.
        })
        .select('*, profiles(full_name)')
        .single();

    return TeamMemberModel.fromJson(memberData);
  }

  // ── leave ──────────────────────────────────────────────────────────────────

  @override
  Future<void> leaveTeam({
    required String teamId,
    required String userId,
  }) async {
    // Delete the membership row — there is no status column to soft-delete.
    await _client
        .from('team_members')
        .delete()
        .eq('team_id', teamId)
        .eq('user_id', userId);
  }
}
