import '../devices/heard_pitch_entity.dart';
import 'played_note_entity.dart';

// What was played, to look at outside the app: the notes played, every
// reading of the microphone with all it heard, and, practising a song, the
// song's notes the player had to play over that time; in quarter notes from
// the start.
final class PlayedSessionEntity {
  const PlayedSessionEntity({
    required this.title,
    required this.description,
    required this.notes,
    required this.heard,
    this.expected = const [],
  });

  // What was played on: the blank sheet, or the song's title.
  final String title;

  // A line on how it was played: the instrument shown, the tempo.
  final String description;
  final List<PlayedNoteEntity> notes;
  final List<(double, List<HeardPitchEntity>)> heard;
  final List<PlayedNoteEntity> expected;
}
