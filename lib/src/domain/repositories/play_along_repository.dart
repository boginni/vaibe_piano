import '../dto/entities/play_along_hands_enum.dart';
import '../dto/entities/play_along_note_entity.dart';
import '../dto/entities/play_along_step_entity.dart';
import '../dto/entities/song_entity.dart';

abstract interface class PlayAlongRepository {
  // Waits for the notes of `parts` from the first step at or after `from`
  // quarter notes, up to `until` (the song's end when null): all of a
  // step's, or as `hands` says.
  // onStep gets each step as it becomes the one to play, then null once the
  // song is played through.
  void start(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double from,
    double? until,
    required void Function(PlayAlongStepEntity? step) onStep,
  });

  // On the notes' hot path.
  void notePlayed(int note);

  // Live practice: the steps from the first at or after `from`, up to
  // `until`, each note judged as it is struck or goes by. Returns the first
  // step, where the cursor waits for the song to begin.
  PlayAlongStepEntity? startLive(
    SongEntity song, {
    required Set<String> parts,
    required PlayAlongHandsEnum hands,
    required double from,
    double? until,
  });

  // On the notes' hot path: whether `note`, struck at `at` quarter notes, is
  // one of the song's starting within `window` of then, not yet played.
  bool strike(int note, {required double at, required double window});

  // The notes gone by unplayed once the cursor is at `at`: more than
  // `window` after they start. By when they start and their pitch.
  List<(double, int)> pass(double at, {required double window});

  // The first step with a note still to play.
  PlayAlongStepEntity? upcoming();

  void stop();

  // The notes of `parts` to hear, in the order they start.
  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  });
}
