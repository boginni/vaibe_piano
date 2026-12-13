import 'package:sheet_music/sheet_music.dart';

import '../dto/entities/blank_sheet/played_note_entity.dart';
import '../dto/entities/instrument_view/instrument_view_enum.dart';

abstract interface class SheetWritingRepository {
  /// A score with the instrument's clefs and no notes: treble and bass for
  /// the piano, treble for the violin, alto for the viola.
  ScoreEntity blank(InstrumentViewEnum instrument, {required int beatsPerBar});

  /// The score holding at least this many bars.
  ScoreEntity withBars(ScoreEntity score, int bars);

  /// The score with the notes struck together written in: their start and
  /// end rounded to `grid` quarters, on the staff each belongs on, split at
  /// the bar lines into tied note values, each cut where a note struck after
  /// it on its staff starts (`laterNotes`, whose end is unknown yet).
  ScoreEntity write(
    ScoreEntity score,
    List<PlayedNoteEntity> chord, {
    required double grid,
    List<PlayedNoteEntity> laterNotes = const [],
  });
}
