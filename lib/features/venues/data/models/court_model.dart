import '../../domain/entities/court.dart';
import '../../domain/entities/court_type.dart';

/// Data model extending [Court] with JSON serialisation for Supabase rows.
///
/// Schema: courts(id, venue_id, sport, name, hourly_price, created_at)
/// NOTE: 'court_type' and 'is_available' columns do not exist in the schema.
/// They are defaulted below until those columns are added to Supabase.
class CourtModel extends Court {
  const CourtModel({
    required super.id,
    required super.venueId,
    required super.name,
    required super.sportType,
    required super.courtType,
    required super.pricePerHour,
    required super.isAvailable,
  });

  factory CourtModel.fromJson(Map<String, dynamic> json) {
    return CourtModel(
      id: json['id'] as String,
      venueId: json['venue_id'] as String,
      name: json['name'] as String,
      // Schema column is 'sport', not 'sport_type'.
      sportType: json['sport'] as String? ?? '',
      // 'court_type' column does not exist in schema; defaulting to indoor.
      courtType: CourtType.indoor,
      // Schema column is 'hourly_price', not 'price_per_hour'.
      pricePerHour: (json['hourly_price'] as num?)?.toDouble() ?? 0.0,
      // 'is_available' column does not exist in schema; defaulting to true.
      isAvailable: true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'venue_id': venueId,
      'name': name,
      // Correct column names for Supabase.
      'sport': sportType,
      'hourly_price': pricePerHour,
    };
  }
}
