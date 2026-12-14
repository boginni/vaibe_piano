import '../dto/entities/play_along/play_along_hands_enum.dart';
import '../dto/entities/play_along/play_along_note_entity.dart';
import '../dto/entities/play_along/play_along_step_entity.dart';
import '../dto/entities/play_along/song_entity.dart';
import '../dto/entities/play_along/records/note_start_record.dart';

abstract interface class PlayAlongRepository {
  void start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double from,
    double? until,
    required void Function(PlayAlongStepEntity? step) onStep,
  });

  void notePlayed(int note);

  PlayAlongStepEntity? startLive(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double from,
    double? until,
  });

  /// How many notes the live run started has, from its first to its last.
  int countLiveNotes();

  /// How far from its time the note was struck, in quarter notes (late when
  /// above 0), or null when no note waits for it, within the window of its
  /// start or, later, while it lasts.
  double? strike(int note, {required double quarters, required double window});

  /// The keys let go, or the pedal that held their notes: how much of each
  /// note played was missing (0 to 1), for those let go too early.
  List<double> release(
    int note, {
    required double quarters,
    required double window,
  });

  List<double> pedal({
    required bool pressed,
    required double quarters,
    required double window,
  });

  /// The notes missed: both their window and the note itself have gone by.
  List<NoteStartRecord> pass(double quarters, {required double window});

  PlayAlongStepEntity? upcoming();

  /// Which of the pitches heard together (MIDI numbers, strongest first) is
  /// the one being played: the nearest to a note expected or to what was
  /// played lately; the strongest when there is neither.
  int primaryPitch(
    List<double> pitches, {
    required Set<int> expectedNotes,
    double? recentPitch,
  });

  void stop();

  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  });
}
