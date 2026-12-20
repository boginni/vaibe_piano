import '../dto/entities/play_along/song_entity.dart';
import '../dto/entities/song_generator/song_generator_options_entity.dart';

abstract interface class SongGeneratorRepository {
  SongEntity generate(SongGeneratorOptionsEntity options, {required int bars});

  SongEntity extend(
    SongEntity song,
    SongGeneratorOptionsEntity options, {
    required int bars,
  });
}
