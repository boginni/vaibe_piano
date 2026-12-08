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

  void stop();

  // The notes of `parts` to hear, in the order they start.
  List<PlayAlongNoteEntity> notesOf(
    SongEntity song, {
    required Set<String> parts,
  });
}
