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
