import '../devices/heard_pitch_entity.dart';
import '../instrument_view/instrument_view_enum.dart';
import 'played_note_entity.dart';

// What was played on the blank sheet, to look at outside the app: the notes
// played, and every reading of the microphone with all it heard, in beats
// from the start.
final class PlayedSessionEntity {
  const PlayedSessionEntity({
    required this.instrument,
    required this.bpm,
    required this.beatsPerBar,
    required this.notes,
    required this.heard,
  });

  final InstrumentViewEnum instrument;
  final int bpm;
  final int beatsPerBar;
  final List<PlayedNoteEntity> notes;
  final List<(double, List<HeardPitchEntity>)> heard;
}
