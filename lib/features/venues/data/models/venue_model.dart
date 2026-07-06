import '../../domain/entities/venue.dart';

/// Data model extending [Venue] with JSON serialisation for Supabase rows.
///
/// Schema: venues(id, owner_id, name, address, city, latitude, longitude,
///                indoor_outdoor, image_url, created_at)
///
/// NOTE: The following columns do NOT exist in the current schema and have been
/// defaulted. Add them to Supabase if you want real values:
///   - 'description'   → always null
///   - 'rating'        → always 0.0
///   - 'total_reviews' → always 0
///   - 'is_active'     → always true
class VenueModel extends Venue {
  const VenueModel({
    required super.id,
    super.ownerId,
    required super.name,
    super.description,
    required super.city,
    super.address,
    super.imageUrl,
    required super.rating,
    required super.totalReviews,
    required super.isActive,
  });

  factory VenueModel.fromJson(Map<String, dynamic> json) {
    return VenueModel(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String?,
      name: json['name'] as String,
      // 'description' column not in schema — returns null.
      description: null,
      city: json['city'] as String,
      address: json['address'] as String?,
      imageUrl: json['image_url'] as String?,
      // 'rating' column not in schema — defaults to 0.0.
      rating: 0.0,
      // 'total_reviews' column not in schema — defaults to 0.
      totalReviews: 0,
      // 'is_active' column not in schema — defaults to true.
      isActive: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'city': city,
      'address': address,
      'image_url': imageUrl,
    };
  }
}
