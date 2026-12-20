import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/play_along/fingering_paste_entity.dart';
import '../dto/entities/play_along/fingering_request_mode_enum.dart';
import '../dto/entities/play_along/sheet_selection_entity.dart';
import '../dto/entities/play_along/song_entity.dart';

abstract interface class FingeringRepository {
  Future<Result<SongEntity>> apply(String path, SongEntity song);

  Future<Result<void>> request(
    String path,
    SongEntity song,
    SheetSelectionEntity selection, {
    required bool isRightHand,
    required bool isLeftHand,
    required FingeringRequestModeEnum mode,
    required bool shouldExplain,
  });

  Future<Result<FingeringPasteEntity>> paste(String path, SongEntity song);

  Future<Result<void>> retry();

  Future<Result<SongEntity>> clear(String path, SongEntity song);
}
