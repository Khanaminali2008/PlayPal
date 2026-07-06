/// Pure Dart business object representing a user's profile.
///
/// Maps to the 'users' table in Supabase:
/// users(id, email, full_name, phone, city, avatar_url, created_at)
class Profile {
  final String id;
  final String? email;
  final String? fullName;
  final String? phone;
  final String? city;
  final String? avatarUrl;

  const Profile({
    required this.id,
    this.email,
    this.fullName,
    this.phone,
    this.city,
    this.avatarUrl,
  });

  Profile copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    String? city,
    String? avatarUrl,
  }) {
    return Profile(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Profile &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email &&
          fullName == other.fullName &&
          phone == other.phone &&
          city == other.city &&
          avatarUrl == other.avatarUrl;

  @override
  int get hashCode =>
      id.hashCode ^
      email.hashCode ^
      fullName.hashCode ^
      phone.hashCode ^
      city.hashCode ^
      avatarUrl.hashCode;

  @override
  String toString() =>
      'Profile(id: $id, email: $email, fullName: $fullName, phone: $phone, city: $city, avatarUrl: $avatarUrl)';
}
