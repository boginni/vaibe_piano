import '../../../../domain/dto/entities/play_along/selection_export_enum.dart';
import '../../../../domain/dto/entities/play_along/sheet_selection_entity.dart';
import '../../../../domain/dto/entities/play_along/song_entity.dart';

abstract interface class SelectionFormat {
  SelectionExportEnum get export;

  String write(SongEntity song, SheetSelectionEntity selection);
}
