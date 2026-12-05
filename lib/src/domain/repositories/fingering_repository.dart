import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/fingering_paste_entity.dart';
import '../dto/entities/song_entity.dart';

// Fingering kept per song file, put on the notes of its score.
abstract interface class FingeringRepository {
  // `song`, read from `path`, with the fingering kept for it.
  Future<Result<SongEntity>> apply(String path, SongEntity song);

  // Reads fingering lines (as SelectionExport.fingeringRequest asks for)
  // from the clipboard. They replace the fingers of the notes they name and
  // are kept with the rest.
  Future<Result<FingeringPasteEntity>> paste(String path, SongEntity song);

  Future<Result<SongEntity>> clear(String path, SongEntity song);
}
