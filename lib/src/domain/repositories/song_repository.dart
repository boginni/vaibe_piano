import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/recent_song_entity.dart';
import '../dto/entities/song_entity.dart';

abstract interface class SongRepository {
  // The path of the song file chosen, or null when none was. `label` names
  // the files offered. The dialog opens in the last song's folder.
  Future<Result<String?>> pick({required String label});

  // A song that loads is remembered as the most recent.
  Future<Result<SongEntity>> load(String path);

  // The latest first.
  Future<Result<List<RecentSongEntity>>> recent();

  Future<Result<void>> forget(String path);
}
