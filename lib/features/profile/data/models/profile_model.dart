import '../../domain/entities/profile.dart';

/// Data model that extends [Profile] with JSON serialisation for Supabase.
///
/// Maps to the 'profiles' table:
/// profiles(id, full_name, phone, city, created_at, updated_at)
///
/// NOTE: 'email' is managed by Supabase Auth (auth.users) — not in profiles.
/// NOTE: 'avatar_url' does not exist in the profiles table — always null.
class ProfileModel extends Profile {
  const ProfileModel({
    required super.id,
    super.email,
    super.fullName,
    super.phone,
    super.city,
    super.avatarUrl,
  });

  /// Creates a [ProfileModel] from a Supabase 'profiles' row map.
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      // email is not in the profiles table — always null from DB.
      email: null,
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      city: json['city'] as String?,
      // avatar_url does not exist in profiles table — always null.
      avatarUrl: null,
    );
  }

  /// Serialises to a map for Supabase upsert into the 'profiles' table.
  /// Only includes columns that actually exist in the schema.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'phone': phone,
      'city': city,
      // 'email' and 'avatar_url' are not upserted — not in profiles table.
    };
  }

  /// Converts a domain [Profile] entity to a [ProfileModel].
  factory ProfileModel.fromEntity(Profile profile) {
    return ProfileModel(
      id: profile.id,
      email: profile.email,
      fullName: profile.fullName,
      phone: profile.phone,
      city: profile.city,
      avatarUrl: profile.avatarUrl,
    );
  }
}
