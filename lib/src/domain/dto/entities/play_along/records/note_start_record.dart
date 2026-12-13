final class NoteStartRecord {
  const NoteStartRecord({
    required this.start,
    required this.note,
  });

  final double start;
  final int note;

  @override
  bool operator ==(Object other) =>
      other is NoteStartRecord && other.start == start && other.note == note;

  @override
  int get hashCode => Object.hash(start, note);
}
