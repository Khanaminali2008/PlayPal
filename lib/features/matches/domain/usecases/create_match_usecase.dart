import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../entities/match.dart';
import '../repositories/match_repository.dart';

/// Creates a new match and auto-enrolls the creator as the organizer.
class CreateMatchUseCase {
  final MatchRepository _repository;
  const CreateMatchUseCase(this._repository);

  Future<Either<Failure, Match>> call({
    required String createdBy,
    required String title,
    required String sport,
    required DateTime scheduledAt,
    required int maxPlayers,
    String? venueId,
    String? description,
    String? locationNote,
  }) {
    return _repository.createMatch(
      createdBy: createdBy,
      title: title,
      sport: sport,
      scheduledAt: scheduledAt,
      maxPlayers: maxPlayers,
      venueId: venueId,
      description: description,
      locationNote: locationNote,
    );
  }
}
