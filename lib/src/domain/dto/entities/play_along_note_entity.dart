// A note to hear: `note` sounds from `start` to `end`, in quarter notes
// from the start of the song, its ties included.
class PlayAlongNoteEntity {
  const PlayAlongNoteEntity({
    required this.note,
    required this.start,
    required this.end,
  });

  final int note;
  final double start;
  final double end;
}
