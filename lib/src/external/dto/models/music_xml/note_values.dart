import 'dart:math' as math;

// Lengths the sheet can draw as one note or rest, in quarter notes.
abstract final class NoteValues {
  static const eps = 1e-6;

  static const _values = [
    (6.0, 'whole', 1),
    (4.0, 'whole', 0),
    (3.0, 'half', 1),
    (2.0, 'half', 0),
    (1.5, 'quarter', 1),
    (1.0, 'quarter', 0),
    (0.75, 'eighth', 1),
    (0.5, 'eighth', 0),
    (0.375, '16th', 1),
    (0.25, '16th', 0),
    (0.1875, '32nd', 1),
    (0.125, '32nd', 0),
    (0.0625, '64th', 0),
  ];

  // `length` as drawable pieces, tied in a row. A tuplet length has no such
  // pieces: it is drawn as one note of the next plain value up (a triplet
  // eighth as an eighth), as its written type would be.
  static List<(double, String, int)> split(double length) {
    final pieces = <(double, String, int)>[];
    var left = length;
    while (left > eps) {
      final value = _values.where((v) => v.$1 <= left + eps).firstOrNull;
      if (value == null) {
        break;
      }
      pieces.add(value);
      left -= value.$1;
    }
    if (left > eps || pieces.isEmpty) {
      return [(length, plainAtLeast(length), 0)];
    }
    return pieces;
  }

  static String plainAtLeast(double length) => _values
      .lastWhere(
        (v) => v.$3 == 0 && v.$1 >= length - eps,
        orElse: () => _values[1],
      )
      .$2;

  // Rounds away float noise, so onsets from different voices meet.
  static double round(double quarters) =>
      (quarters / eps).roundToDouble() * eps;

  static double quartersOfTime(String beats, String beatType) =>
      beats
          .split('+')
          .map((b) => int.tryParse(b.trim()) ?? 0)
          .fold<int>(0, (a, b) => a + b) *
      4 /
      math.max(1, int.tryParse(beatType) ?? 4);
}
