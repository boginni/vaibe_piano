final class PartNoteRecord {
  const PartNoteRecord({
    required this.part,
    required this.note,
  });

  final String part;
  final int note;

  @override
  bool operator ==(Object other) =>
      other is PartNoteRecord && other.part == part && other.note == note;

  @override
  int get hashCode => Object.hash(part, note);
}
