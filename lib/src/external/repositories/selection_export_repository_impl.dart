import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/play_along/selection_export_enum.dart';
import '../../domain/dto/entities/play_along/sheet_selection_entity.dart';
import '../../domain/dto/entities/play_along/song_entity.dart';
import '../../domain/failures/song_failure.dart';
import '../../domain/repositories/selection_export_repository.dart';
import '../datasources/clipboard_datasource.dart';
import '../dto/models/selection_formats/selection_format.dart';

class SelectionExportRepositoryImpl implements SelectionExportRepository {
  const SelectionExportRepositoryImpl(this.clipboard, this.formats);

  final ClipboardDatasource clipboard;

  final List<SelectionFormat> formats;

  @override
  Future<Result<void>> copy(
    SongEntity song,
    SheetSelectionEntity selection, {
    required SelectionExportEnum exportFormat,
  }) async {
    try {
      final format = formats.firstWhere((f) => f.export == exportFormat);

      await clipboard.copy(format.write(song, selection));
      return const Result.success();
    } catch (e, s) {
      return Result.failure(SelectionExportFailure(e, s));
    }
  }
}
