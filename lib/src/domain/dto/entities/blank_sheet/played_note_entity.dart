/// A note whose [start] and [end] count quarters from the sheet's start.
final class PlayedNoteEntity {
  const PlayedNoteEntity({
    required this.note,
    required this.start,
    required this.end,
  });

  final int note;
  final double start;
  final double end;
}
