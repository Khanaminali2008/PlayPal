/// Pure Dart business object representing a sports venue.
class Venue {
  final String id;
  final String? ownerId;
  final String name;
  final String? description;
  final String city;
  final String? address;
  final String? imageUrl;
  final double rating;
  final int totalReviews;
  final bool isActive;

  const Venue({
    required this.id,
    this.ownerId,
    required this.name,
    this.description,
    required this.city,
    this.address,
    this.imageUrl,
    required this.rating,
    required this.totalReviews,
    required this.isActive,
  });

  Venue copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? description,
    String? city,
    String? address,
    String? imageUrl,
    double? rating,
    int? totalReviews,
    bool? isActive,
  }) {
    return Venue(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      description: description ?? this.description,
      city: city ?? this.city,
      address: address ?? this.address,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      totalReviews: totalReviews ?? this.totalReviews,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Venue &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Venue(id: $id, name: $name, city: $city)';
}
