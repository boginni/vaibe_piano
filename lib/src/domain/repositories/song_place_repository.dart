import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/play_along/song_place_entity.dart';

abstract interface class SongPlaceRepository {
  Future<Result<SongPlaceEntity?>> read(String path);

  Future<Result<void>> save(String path, SongPlaceEntity place);
}
