/// A note played on the blank sheet: from when it was struck to when it was
/// let go, in quarter notes from the sheet's start.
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
