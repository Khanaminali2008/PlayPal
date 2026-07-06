import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/match_player_role.dart';
import '../../domain/entities/match_player_status.dart';
import '../../domain/entities/match_status.dart';
import '../models/match_model.dart';
import '../models/match_player_model.dart';

/// Abstract remote data source for match operations.
abstract class MatchRemoteDataSource {
  Future<List<MatchModel>> getOpenMatches();
  Future<List<MatchModel>> getMatchesByUser({required String userId});
  Future<MatchModel> getMatchById({required String matchId});
  Future<List<MatchPlayerModel>> getMatchPlayers({required String matchId});
  Future<MatchModel> createMatch({
    required String createdBy,
    required String title,
    required String sport,
    required DateTime scheduledAt,
    required int maxPlayers,
    String? venueId,
    String? description,
    String? locationNote,
  });
  Future<MatchPlayerModel> joinMatch({
    required String matchId,
    required String userId,
  });
  Future<void> leaveMatch({
    required String matchId,
    required String userId,
  });
  Future<MatchModel> cancelMatch({required String matchId});
}

/// Supabase implementation of [MatchRemoteDataSource].
class MatchRemoteDataSourceImpl implements MatchRemoteDataSource {
  final SupabaseClient _client;

  MatchRemoteDataSourceImpl(this._client);

  // ── Select fragment reused across multiple queries ─────────────────────────
  //
  // Joins:
  //   • venues(name) — optional venue name
  //   • match_players — full list so we can count active rows client-side
  static const String _matchSelect =
      '*, venues(name), match_players(id, status)';

  // ── matches ────────────────────────────────────────────────────────────────

  @override
  Future<List<MatchModel>> getOpenMatches() async {
    final data = await _client
        .from('matches')
        .select(_matchSelect)
        .inFilter('status', [
          MatchStatus.open.dbValue,
          MatchStatus.full.dbValue,
        ])
        .order('start_datetime', ascending: true);

    return data.map((row) => MatchModel.fromJson(row)).toList();
  }

  @override
  Future<List<MatchModel>> getMatchesByUser({required String userId}) async {
    // Fetch matches created by the user.
    final created = await _client
        .from('matches')
        .select(_matchSelect)
        .eq('created_by', userId)
        .order('start_datetime', ascending: false);

    // Fetch matches the user has joined as an active player.
    final joinedRows = await _client
        .from('match_players')
        .select('match_id')
        .eq('user_id', userId)
        .eq('status', MatchPlayerStatus.active.dbValue);

    final joinedIds = joinedRows
        .map((r) => r['match_id'] as String)
        .where((id) => !created.any((m) => m['id'] == id))
        .toList();

    List<Map<String, dynamic>> joined = [];
    if (joinedIds.isNotEmpty) {
      joined = await _client
          .from('matches')
          .select(_matchSelect)
          .inFilter('id', joinedIds)
          .order('start_datetime', ascending: false);
    }

    final all = [...created, ...joined];
    return all.map((row) => MatchModel.fromJson(row)).toList();
  }

  @override
  Future<MatchModel> getMatchById({required String matchId}) async {
    final data = await _client
        .from('matches')
        .select(_matchSelect)
        .eq('id', matchId)
        .single();

    return MatchModel.fromJson(data);
  }

  // ── match_players ──────────────────────────────────────────────────────────

  @override
  Future<List<MatchPlayerModel>> getMatchPlayers({
    required String matchId,
  }) async {
    final data = await _client
        .from('match_players')
        .select('*, profiles(full_name)')
        .eq('match_id', matchId)
        .eq('status', MatchPlayerStatus.active.dbValue)
        .order('joined_at', ascending: true);

    return data.map((row) => MatchPlayerModel.fromJson(row)).toList();
  }

  // ── create ─────────────────────────────────────────────────────────────────

  @override
  Future<MatchModel> createMatch({
    required String createdBy,
    required String title,
    required String sport,
    required DateTime scheduledAt,
    required int maxPlayers,
    String? venueId,
    String? description,
    String? locationNote,
  }) async {
    // 1. Insert match row.
    final matchData = await _client
        .from('matches')
        .insert({
          'created_by': createdBy,
          if (venueId != null) 'venue_id': venueId,
          'title': title,
          'sport': sport,
          if (description != null) 'description': description,
          if (locationNote != null) 'location_note': locationNote,
          'start_datetime': scheduledAt.toUtc().toIso8601String(),
          'max_players': maxPlayers,
          'status': MatchStatus.open.dbValue,
        })
        .select('id')
        .single();

    final matchId = matchData['id'] as String;

    // 2. Auto-enroll creator as the organizer player.
    await _client.from('match_players').insert({
      'match_id': matchId,
      'user_id': createdBy,
      'role': MatchPlayerRole.organizer.dbValue,
      'status': MatchPlayerStatus.active.dbValue,
    });

    // 3. Re-fetch the full match row with joins.
    return getMatchById(matchId: matchId);
  }

  // ── join ───────────────────────────────────────────────────────────────────

  @override
  Future<MatchPlayerModel> joinMatch({
    required String matchId,
    required String userId,
  }) async {
    // 1. Insert player row.
    final playerData = await _client
        .from('match_players')
        .insert({
          'match_id': matchId,
          'user_id': userId,
          'role': MatchPlayerRole.player.dbValue,
          'status': MatchPlayerStatus.active.dbValue,
        })
        .select('*, profiles(full_name)')
        .single();

    // 2. Count active players after joining.
    final countResult = await _client
        .from('match_players')
        .select('id')
        .eq('match_id', matchId)
        .eq('status', MatchPlayerStatus.active.dbValue);

    final count = (countResult as List).length;

    // 3. Fetch match max_players to determine if we should mark it full.
    final matchData = await _client
        .from('matches')
        .select('max_players')
        .eq('id', matchId)
        .single();

    final maxPlayers = matchData['max_players'] as int;

    if (count >= maxPlayers) {
      await _client
          .from('matches')
          .update({'status': MatchStatus.full.dbValue})
          .eq('id', matchId);
    }

    return MatchPlayerModel.fromJson(playerData);
  }

  // ── leave ──────────────────────────────────────────────────────────────────

  @override
  Future<void> leaveMatch({
    required String matchId,
    required String userId,
  }) async {
    // 1. Mark the player row as 'left'.
    await _client
        .from('match_players')
        .update({'status': MatchPlayerStatus.left.dbValue})
        .eq('match_id', matchId)
        .eq('user_id', userId);

    // 2. If match was 'full', revert to 'open' now that there's a spot.
    final matchData = await _client
        .from('matches')
        .select('status')
        .eq('id', matchId)
        .single();

    if (matchData['status'] == MatchStatus.full.dbValue) {
      await _client
          .from('matches')
          .update({'status': MatchStatus.open.dbValue})
          .eq('id', matchId);
    }
  }

  // ── cancel ─────────────────────────────────────────────────────────────────

  @override
  Future<MatchModel> cancelMatch({required String matchId}) async {
    final data = await _client
        .from('matches')
        .update({'status': MatchStatus.cancelled.dbValue})
        .eq('id', matchId)
        .select(_matchSelect)
        .single();

    return MatchModel.fromJson(data);
  }
}
