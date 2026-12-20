import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/play_along/song_entity.dart';
import '../dto/entities/song_generator/song_generator_options_entity.dart';

abstract interface class SongGeneratorRepository {
  Future<Result<SongEntity>> generate(
    SongGeneratorOptionsEntity options, {
    required int bars,
  });

  Future<Result<SongEntity>> extend(
    SongEntity song,
    SongGeneratorOptionsEntity options, {
    required int bars,
  });
}
