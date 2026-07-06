import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile_model.dart';
import '../models/user_sport_model.dart';

/// Abstract remote data source for profile and sport operations.
abstract class ProfileRemoteDataSource {
  Future<ProfileModel?> getProfile({required String userId});
  Future<ProfileModel> upsertProfile({required ProfileModel profile});
  Future<List<UserSportModel>> getUserSports({required String userId});
  Future<UserSportModel> addUserSport({required UserSportModel sport});
  Future<UserSportModel> updateUserSport({required UserSportModel sport});
  Future<void> deleteUserSport({required String sportId});
}

/// Concrete implementation of [ProfileRemoteDataSource] using Supabase.
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final SupabaseClient _client;

  ProfileRemoteDataSourceImpl(this._client);

  // ── profiles ─────────────────────────────────────────────────────────────────

  @override
  Future<ProfileModel?> getProfile({required String userId}) async {
    final data = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (data == null) return null;
    return ProfileModel.fromJson(data);
  }

  @override
  Future<ProfileModel> upsertProfile({required ProfileModel profile}) async {
    final data = await _client
        .from('profiles')
        .upsert(profile.toJson())
        .select()
        .single();

    return ProfileModel.fromJson(data);
  }

  // ── user_sports ──────────────────────────────────────────────────────────────

  @override
  Future<List<UserSportModel>> getUserSports({required String userId}) async {
    final data = await _client
        .from('user_sports')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: true);

    return (data as List)
        .map((row) => UserSportModel.fromJson(row as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<UserSportModel> addUserSport({required UserSportModel sport}) async {
    final data = await _client
        .from('user_sports')
        .insert(sport.toInsertJson())
        .select()
        .single();

    return UserSportModel.fromJson(data);
  }

  @override
  Future<UserSportModel> updateUserSport(
      {required UserSportModel sport}) async {
    final data = await _client
        .from('user_sports')
        .update({
          'sport_name': sport.sportName,
          'skill_level': sport.skillLevel.dbValue,
        })
        .eq('id', sport.id)
        .select()
        .single();

    return UserSportModel.fromJson(data);
  }

  @override
  Future<void> deleteUserSport({required String sportId}) async {
    await _client.from('user_sports').delete().eq('id', sportId);
  }
}
