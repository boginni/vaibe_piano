final class NoteValueRecord {
  const NoteValueRecord({
    required this.quarters,
    required this.type,
    required this.dots,
  });

  final double quarters;
  final String type;
  final int dots;

  @override
  bool operator ==(Object other) =>
      other is NoteValueRecord &&
      other.quarters == quarters &&
      other.type == type &&
      other.dots == dots;

  @override
  int get hashCode => Object.hash(quarters, type, dots);
}
