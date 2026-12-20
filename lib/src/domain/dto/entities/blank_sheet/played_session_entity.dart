import 'records/heard_pitches_record.dart';
import 'played_note_entity.dart';

final class PlayedSessionEntity {
  const PlayedSessionEntity({
    required this.title,
    required this.description,
    required this.notes,
    required this.heard,
    this.expected = const [],
  });

  final String title;

  final String description;
  final List<PlayedNoteEntity> notes;
  final List<HeardPitchesRecord> heard;
  final List<PlayedNoteEntity> expected;
}
