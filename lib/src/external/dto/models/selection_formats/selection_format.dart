import '../../../../domain/dto/entities/selection_export_enum.dart';
import '../../../../domain/dto/entities/sheet_selection_entity.dart';
import '../../../../domain/dto/entities/song_entity.dart';

// One way of writing a selection out, as SongFormat is one way of reading a
// song in.
abstract interface class SelectionFormat {
  SelectionExportEnum get export;

  String write(SongEntity song, SheetSelectionEntity selection);
}
