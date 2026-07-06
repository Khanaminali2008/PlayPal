import 'match_status.dart';

/// Pure Dart domain entity representing a sports match.
///
/// Maps to the `matches` table:
/// matches(id, created_by, venue_id, title, sport, description,
///         location_note, scheduled_at, max_players, status, created_at)
class Match {
  final String id;
  final String createdBy;
  final String? venueId;
  final String title;
  final String sport;
  final String? description;
  final String? locationNote;
  final DateTime scheduledAt;
  final int maxPlayers;
  final MatchStatus status;
  final DateTime? createdAt;

  // Denormalised fields hydrated from joined queries for display purposes.
  final String? venueName;
  final int currentPlayerCount;

  const Match({
    required this.id,
    required this.createdBy,
    this.venueId,
    required this.title,
    required this.sport,
    this.description,
    this.locationNote,
    required this.scheduledAt,
    required this.maxPlayers,
    required this.status,
    this.createdAt,
    this.venueName,
    this.currentPlayerCount = 0,
  });

  /// Whether there is still at least one spot available.
  bool get hasAvailableSpot => currentPlayerCount < maxPlayers;

  /// Remaining spots.
  int get availableSpots => maxPlayers - currentPlayerCount;

  Match copyWith({
    String? id,
    String? createdBy,
    String? venueId,
    String? title,
    String? sport,
    String? description,
    String? locationNote,
    DateTime? scheduledAt,
    int? maxPlayers,
    MatchStatus? status,
    DateTime? createdAt,
    String? venueName,
    int? currentPlayerCount,
  }) {
    return Match(
      id: id ?? this.id,
      createdBy: createdBy ?? this.createdBy,
      venueId: venueId ?? this.venueId,
      title: title ?? this.title,
      sport: sport ?? this.sport,
      description: description ?? this.description,
      locationNote: locationNote ?? this.locationNote,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      maxPlayers: maxPlayers ?? this.maxPlayers,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      venueName: venueName ?? this.venueName,
      currentPlayerCount: currentPlayerCount ?? this.currentPlayerCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Match && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Match(id: $id, title: $title, status: ${status.name})';
}
