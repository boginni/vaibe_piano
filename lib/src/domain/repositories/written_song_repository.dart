import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/play_along/song_entity.dart';
import '../dto/entities/song_writing/written_song_entity.dart';
import '../dto/entities/song_writing/written_song_summary_entity.dart';

abstract interface class WrittenSongRepository {
  Future<Result<List<WrittenSongSummaryEntity>>> songs();

  Future<Result<WrittenSongEntity>> open(String id);

  Future<Result<WrittenSongEntity>> create(SongEntity song);

  Future<Result<WrittenSongEntity>> save(String id, SongEntity song);

  Future<Result<void>> delete(String id);

  Future<Result<String>> export(String id);
}
