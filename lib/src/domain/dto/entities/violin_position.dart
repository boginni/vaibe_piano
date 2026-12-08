// Where a note is played on a violin in first position: its string (0 = G,
// 1 = D, 2 = A, 3 = E) and its tape (the marks a learner's fingerboard has,
// 0 the open string to 8 the high fourth finger). The highest string that
// reaches it plays it, so the next open string is used before a fourth
// finger.
final class ViolinPosition {
  const ViolinPosition(this.string, this.tape);

  // G3, D4, A4, E5.
  static const openStrings = [55, 62, 69, 76];

  // A tape per semitone above the open string.
  static const tapes = ['0', 'L1', '1', 'L2', '2', '3', 'L4', '4', 'H4'];

  final int string;
  final int tape;

  // Null outside first position.
  static ViolinPosition? of(int note) {
    for (var string = openStrings.length - 1; string >= 0; string--) {
      final tape = note - openStrings[string];
      if (tape >= 0) {
        return tape < tapes.length ? ViolinPosition(string, tape) : null;
      }
    }
    return null;
  }

  // As the tape reads: '0', 'L1', '1', … 'H4'.
  String get label => tapes[tape];

  @override
  bool operator ==(Object other) =>
      other is ViolinPosition && other.string == string && other.tape == tape;

  @override
  int get hashCode => Object.hash(string, tape);

  @override
  String toString() => 'ViolinPosition($string, $label)';
}
