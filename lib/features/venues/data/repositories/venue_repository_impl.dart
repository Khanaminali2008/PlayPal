import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

import '../../../../core/errors/failures.dart';
import '../../domain/entities/court.dart';
import '../../domain/entities/venue.dart';
import '../../domain/entities/venue_facility.dart';
import '../../domain/repositories/venue_repository.dart';
import '../datasources/venue_remote_datasource.dart';

/// Concrete implementation of [VenueRepository] with Supabase error mapping.
class VenueRepositoryImpl implements VenueRepository {
  final VenueRemoteDataSource _remoteDataSource;

  VenueRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<Venue>>> getVenues({String? city}) async {
    try {
      final models = await _remoteDataSource.getVenues(city: city);
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Venue>> getVenueById({required String id}) async {
    try {
      final model = await _remoteDataSource.getVenueById(id: id);
      return Right(model);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<VenueFacility>>> getFacilities({
    required String venueId,
  }) async {
    try {
      final models = await _remoteDataSource.getFacilities(venueId: venueId);
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Court>>> getCourts({
    required String venueId,
  }) async {
    try {
      final models = await _remoteDataSource.getCourts(venueId: venueId);
      return Right(models);
    } on supabase.PostgrestException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
