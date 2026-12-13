import 'dart:math' as math;

import '../note_value_record.dart';

abstract final class NoteValues {
  static const eps = 1e-6;

  static const _values = [
    NoteValueRecord(quarters: 6.0, type: 'whole', dots: 1),
    NoteValueRecord(quarters: 4.0, type: 'whole', dots: 0),
    NoteValueRecord(quarters: 3.0, type: 'half', dots: 1),
    NoteValueRecord(quarters: 2.0, type: 'half', dots: 0),
    NoteValueRecord(quarters: 1.5, type: 'quarter', dots: 1),
    NoteValueRecord(quarters: 1.0, type: 'quarter', dots: 0),
    NoteValueRecord(quarters: 0.75, type: 'eighth', dots: 1),
    NoteValueRecord(quarters: 0.5, type: 'eighth', dots: 0),
    NoteValueRecord(quarters: 0.375, type: '16th', dots: 1),
    NoteValueRecord(quarters: 0.25, type: '16th', dots: 0),
    NoteValueRecord(quarters: 0.1875, type: '32nd', dots: 1),
    NoteValueRecord(quarters: 0.125, type: '32nd', dots: 0),
    NoteValueRecord(quarters: 0.0625, type: '64th', dots: 0),
  ];

  static List<NoteValueRecord> split(double length) {
    final pieces = <NoteValueRecord>[];

    var remainingLength = length;

    while (remainingLength > eps) {
      final value = _values
          .where((v) => v.quarters <= remainingLength + eps)
          .firstOrNull;

      if (value == null) {
        break;
      }

      pieces.add(value);
      remainingLength -= value.quarters;
    }

    if (remainingLength > eps || pieces.isEmpty) {
      return [
        NoteValueRecord(quarters: length, type: plainAtLeast(length), dots: 0),
      ];
    }

    return pieces;
  }

  static String plainAtLeast(double length) => _values
      .lastWhere(
        (v) => v.dots == 0 && v.quarters >= length - eps,
        orElse: () => _values[1],
      )
      .type;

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
