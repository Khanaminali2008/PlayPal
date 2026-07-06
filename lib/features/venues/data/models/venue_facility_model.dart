import '../../domain/entities/venue_facility.dart';

/// Data model extending [VenueFacility] with JSON serialisation.
///
/// Schema: venue_facilities(id, venue_id, facility)
/// NOTE: The 'name' and 'icon_name' columns do not exist in the schema.
/// The [name] property is populated from the 'facility' column.
/// The [iconName] is hardcoded to 'star' as it has no DB backing.
class VenueFacilityModel extends VenueFacility {
  const VenueFacilityModel({
    required super.id,
    required super.venueId,
    required super.name,
    required super.iconName,
  });

  factory VenueFacilityModel.fromJson(Map<String, dynamic> json) {
    return VenueFacilityModel(
      id: json['id'] as String,
      venueId: json['venue_id'] as String,
      // 'facility' is the actual column name in the venue_facilities table.
      name: json['facility'] as String? ?? '',
      // 'icon_name' column does not exist; defaulting until column is added.
      iconName: 'star',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'venue_id': venueId,
      // Write back using the correct column name.
      'facility': name,
    };
  }
}
