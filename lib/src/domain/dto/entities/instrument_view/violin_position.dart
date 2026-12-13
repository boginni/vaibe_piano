import 'bowed_strings_entity.dart';

/// Where a note is played in first position on a bowed instrument: its
/// string (0 the lowest) and its tape.
final class ViolinPosition {
  const ViolinPosition(this.string, this.tape);

  static final openStrings = BowedStringsEntity.violin.openStrings;

  static const tapes = ['0', 'L1', '1', 'L2', '2', '3', 'L4', '4', 'H4'];

  final int string;
  final int tape;

  static ViolinPosition? of(
    int note, {
    BowedStringsEntity strings = BowedStringsEntity.violin,
  }) {
    final openStrings = strings.openStrings;

    for (var string = openStrings.length - 1; string >= 0; string--) {
      final tape = note - openStrings[string];

      if (tape >= 0) {
        return tape < tapes.length ? ViolinPosition(string, tape) : null;
      }
    }

    return null;
  }

  String get label => tapes[tape];

  @override
  bool operator ==(Object other) =>
      other is ViolinPosition && other.string == string && other.tape == tape;

  @override
  int get hashCode => Object.hash(string, tape);

  @override
  String toString() => 'ViolinPosition($string, $label)';
}
