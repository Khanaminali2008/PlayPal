import '../../domain/entities/match.dart';
import '../../domain/entities/match_status.dart';

/// Data model extending [Match] with JSON serialisation for Supabase rows.
///
/// Schema: matches(id, created_by, venue_id, title, sport, description,
///                  location_note, scheduled_at, max_players, status, created_at)
///
/// The datasource joins `venues(name)` and `match_players(count)` so the
/// denormalised display fields (venueName, currentPlayerCount) are populated
/// from the nested response when available.
class MatchModel extends Match {
  const MatchModel({
    required super.id,
    required super.createdBy,
    super.venueId,
    required super.title,
    required super.sport,
    super.description,
    super.locationNote,
    required super.scheduledAt,
    required super.maxPlayers,
    required super.status,
    super.createdAt,
    super.venueName,
    super.currentPlayerCount,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    // Nested venue row from Supabase join: venues(name)
    final venueJson = json['venues'] as Map<String, dynamic>?;

    // Active player count from aggregate or joined count
    final int playerCount = _resolvePlayerCount(json);

    // Column name compatibility:
    //   Pre-migration DB:  organizer_id | start_datetime
    //   Post-migration DB: created_by   | scheduled_at
    final createdBy =
        (json['created_by'] ?? json['organizer_id']) as String? ?? '';
    final scheduledRaw =
        (json['scheduled_at'] ?? json['start_datetime']) as String?;

    return MatchModel(
      id: json['id'] as String,
      createdBy: createdBy,
      venueId: json['venue_id'] as String?,
      // title does not exist pre-migration — fall back to sport name
      title: (json['title'] as String?) ?? (json['sport'] as String? ?? ''),
      sport: json['sport'] as String? ?? '',
      description: json['description'] as String?,
      locationNote: json['location_note'] as String?,
      scheduledAt: scheduledRaw != null
          ? DateTime.parse(scheduledRaw).toLocal()
          : DateTime.now(),
      maxPlayers: json['max_players'] as int? ?? 10,
      status: MatchStatus.fromString(json['status'] as String?),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String).toLocal()
          : null,
      venueName: venueJson?['name'] as String?,
      currentPlayerCount: playerCount,
    );
  }

  /// Resolves the active player count from the JSON response.
  ///
  /// Supabase can return the count in a few different shapes:
  ///   • `match_players` as a List (when joined)
  ///   • `player_count` as an int (from a computed column or RPC)
  static int _resolvePlayerCount(Map<String, dynamic> json) {
    // Shape 1: computed/aliased int column
    final rawCount = json['player_count'];
    if (rawCount is int) return rawCount;

    // Shape 2: joined list of active player rows
    final players = json['match_players'];
    if (players is List) {
      return players
          .where((p) => (p as Map<String, dynamic>)['status'] == 'active')
          .length;
    }

    return 0;
  }

  /// Minimal payload for inserting a new match row.
  Map<String, dynamic> toInsertJson() {
    return {
      'created_by': createdBy,
      if (venueId != null) 'venue_id': venueId,
      'title': title,
      'sport': sport,
      if (description != null) 'description': description,
      if (locationNote != null) 'location_note': locationNote,
      'scheduled_at': scheduledAt.toUtc().toIso8601String(),
      'max_players': maxPlayers,
      'status': MatchStatus.open.dbValue,
    };
  }
}
