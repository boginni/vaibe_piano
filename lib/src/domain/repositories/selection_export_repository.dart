import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/play_along/selection_export_enum.dart';
import '../dto/entities/play_along/sheet_selection_entity.dart';
import '../dto/entities/play_along/song_entity.dart';

abstract interface class SelectionExportRepository {
  Future<Result<void>> copy(
    SongEntity song,
    SheetSelectionEntity selection, {
    required SelectionExportEnum exportFormat,
  });
}
