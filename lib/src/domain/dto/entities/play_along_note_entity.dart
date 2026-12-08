// A note to hear: `note` sounds from `start` to `end`, in quarter notes
// from the start of the song, its ties included, played by the instrument of
// `part`. `right` and `left` say which hands play it: a part of one staff is
// either hand's.
class PlayAlongNoteEntity {
  const PlayAlongNoteEntity({
    required this.part,
    required this.note,
    required this.start,
    required this.end,
    this.right = true,
    this.left = true,
  });

  final String part;
  final int note;
  final double start;
  final double end;
  final bool right;
  final bool left;
}
