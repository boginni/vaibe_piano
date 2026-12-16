import 'note_hand_enum.dart';

class PlayAlongNoteEntity {
  const PlayAlongNoteEntity({
    required this.part,
    required this.note,
    required this.start,
    required this.end,
    this.right = true,
    this.left = true,
    this.percussion = false,
  });

  final String part;
  final int note;
  final double start;
  final double end;
  final bool right;
  final bool left;

  /// A drum's note: [note] is the General MIDI drum it sounds, not a key.
  final bool percussion;

  NoteHandEnum get hand {
    if (right == left) {
      return NoteHandEnum.either;
    }

    return right ? NoteHandEnum.right : NoteHandEnum.left;
  }
}
