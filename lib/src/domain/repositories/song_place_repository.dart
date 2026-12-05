import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/song_place_entity.dart';

// Where practice of each song file was left, to go on from there.
abstract interface class SongPlaceRepository {
  // Null for a song never practised.
  Future<Result<SongPlaceEntity?>> read(String path);

  Future<Result<void>> save(String path, SongPlaceEntity place);
}
