import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/selection_export_enum.dart';
import '../dto/entities/sheet_selection_entity.dart';
import '../dto/entities/song_entity.dart';

abstract interface class SelectionExportRepository {
  // Writes the selection of `song` as `export` and puts it on the clipboard.
  Future<Result<void>> copy(
    SongEntity song,
    SheetSelectionEntity selection, {
    required SelectionExportEnum export,
  });
}
