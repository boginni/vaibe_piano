import '../dto/entities/play_along/song_entity.dart';
import '../dto/entities/song_generator/song_generator_options_entity.dart';

/// Pure and synchronous: no files, no network, no account.
abstract interface class SongGeneratorRepository {
  SongEntity generate(SongGeneratorOptionsEntity options, {required int bars});

  /// The song, as `generate` made it with the same options, going on up to
  /// this many bars; those it already has stay as they are.
  SongEntity extend(
    SongEntity song,
    SongGeneratorOptionsEntity options, {
    required int bars,
  });
}
