import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/fingering_paste_entity.dart';
import '../dto/entities/fingering_request_mode_enum.dart';
import '../dto/entities/sheet_selection_entity.dart';
import '../dto/entities/song_entity.dart';

// Fingering asked of a chat assistant, checked and kept per song file, and
// put on the notes of its score.
abstract interface class FingeringRepository {
  // `song`, read from `path`, with the fingering kept for it.
  Future<Result<SongEntity>> apply(String path, SongEntity song);

  // Copies a request for the fingering of `selection`, one section per hand
  // asked for, and remembers it to check the answer against.
  Future<Result<void>> request(
    String path,
    SongEntity song,
    SheetSelectionEntity selection, {
    required bool right,
    required bool left,
    required FingeringRequestModeEnum mode,
    required bool explain,
  });

  // Checks the answer on the clipboard against the last request; the lines
  // that fit replace the fingers of their notes and are kept.
  Future<Result<FingeringPasteEntity>> paste(String path, SongEntity song);

  // Copies a request, in safe mode, for the lines the last paste couldn't
  // use. Its answer is pasted as any other.
  Future<Result<void>> retry();

  Future<Result<SongEntity>> clear(String path, SongEntity song);
}
