import 'package:sheet_music/sheet_music.dart';

import '../dto/entities/blank_sheet/played_note_entity.dart';
import '../dto/entities/instrument_view/instrument_view_enum.dart';

abstract interface class SheetWritingRepository {
  ScoreEntity blank(InstrumentViewEnum instrument, {required int beatsPerBar});

  ScoreEntity withBars(ScoreEntity score, int bars);

  ScoreEntity write(
    ScoreEntity score,
    List<PlayedNoteEntity> chord, {
    required double grid,
    List<PlayedNoteEntity> laterNotes = const [],
  });
}
