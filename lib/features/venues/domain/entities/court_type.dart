/// Represents the physical type of a sports court.
enum CourtType {
  indoor,
  outdoor,
  rooftop;

  static CourtType fromString(String value) {
    return CourtType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => CourtType.indoor,
    );
  }

  String get dbValue => name;

  String get label {
    switch (this) {
      case CourtType.indoor:
        return 'Indoor';
      case CourtType.outdoor:
        return 'Outdoor';
      case CourtType.rooftop:
        return 'Rooftop';
    }
  }
}
