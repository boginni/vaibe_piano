import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/levels/level_entity.dart';
import '../dto/entities/play_along/recent_song_entity.dart';
import '../dto/entities/play_along/song_entity.dart';

abstract interface class SongRepository {
  Future<Result<String?>> pick({required String label});

  Future<Result<SongEntity>> load(String path);

  Future<Result<SongEntity>> loadLevel(LevelEntity level);

  Future<Result<List<RecentSongEntity>>> recent();

  Future<Result<void>> forget(String path);

  Future<Result<bool>> wasOpen();

  Future<Result<void>> closed();
}
