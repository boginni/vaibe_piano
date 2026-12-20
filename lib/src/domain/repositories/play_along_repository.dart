import '../dto/entities/play_along/note_hold_entity.dart';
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
    required double fromQuarters,
    double? untilQuarters,
    required void Function(PlayAlongStepEntity? step) onStep,
  });

  void notePlayed(int note);

  PlayAlongStepEntity? startLive(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double fromQuarters,
    double? untilQuarters,
  });

  int countLiveNotes();

  /// Returns how late [note] was struck, in quarters, or null if unexpected.
  double? strike(int note, {required double quarters, required double window});

  List<NoteHoldEntity> release(
    int note, {
    required double quarters,
    required double window,
  });

  List<NoteHoldEntity> pedal({
    required bool isPressed,
    required double quarters,
    required double window,
  });

  List<NoteHoldEntity> heldPastEnd(double quarters, {required double window});

  List<NoteStartRecord> pass(double quarters, {required double window});

  PlayAlongStepEntity? upcoming();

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
