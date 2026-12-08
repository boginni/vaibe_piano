import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/fingering_paste_entity.dart';
import '../dto/entities/fingering_request_mode_enum.dart';
import '../dto/entities/sheet_selection_entity.dart';
import '../dto/entities/song_entity.dart';

abstract interface class FingeringRepository {
  Future<Result<SongEntity>> apply(String path, SongEntity song);

  Future<Result<void>> request(
    String path,
    SongEntity song,
    SheetSelectionEntity selection, {
    required bool right,
    required bool left,
    required FingeringRequestModeEnum mode,
    required bool explain,
  });

  Future<Result<FingeringPasteEntity>> paste(String path, SongEntity song);

  Future<Result<void>> retry();

  Future<Result<SongEntity>> clear(String path, SongEntity song);
}
