import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/play_along/song_place_entity.dart';
import '../../domain/failures/song_place_failure.dart';
import '../../domain/repositories/song_place_repository.dart';
import '../datasources/song_places_datasource.dart';
import '../dto/models/song_place_model.dart';

class SongPlaceRepositoryImpl implements SongPlaceRepository {
  const SongPlaceRepositoryImpl(this.places);

  final SongPlacesDatasource places;

  @override
  Future<Result<SongPlaceEntity?>> read(String path) async {
    try {
      final savedPlace = await places.read(path);

      return Result.success(
        savedPlace == null ? null : SongPlaceModel.fromJson(savedPlace),
      );
    } catch (e, s) {
      return Result.failure(SongPlaceFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(String path, SongPlaceEntity place) async {
    try {
      await places.write(path, SongPlaceModel.toJson(place));
      return const Result.success();
    } catch (e, s) {
      return Result.failure(SongPlaceFailure(e, s));
    }
  }
}
