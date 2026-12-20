import 'dart:math' as math;

import '../records/note_value_record.dart';

class NoteLengthModel {
  const NoteLengthModel(this.quarters);

  factory NoteLengthModel.ofTimeSignature(String beats, String beatType) {
    final beatCount = beats
        .split('+')
        .map((beat) => int.tryParse(beat.trim()) ?? 0)
        .fold<int>(0, (total, beat) => total + beat);

    return NoteLengthModel(
      beatCount * 4 / math.max(1, int.tryParse(beatType) ?? 4),
    );
  }

  final double quarters;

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

  List<NoteValueRecord> split() {
    final pieces = <NoteValueRecord>[];

    var remainingLength = quarters;

    while (remainingLength > eps) {
      final noteValue = _values
          .where((v) => v.quarters <= remainingLength + eps)
          .firstOrNull;

      if (noteValue == null) {
        break;
      }

      pieces.add(noteValue);
      remainingLength -= noteValue.quarters;
    }

    if (remainingLength > eps || pieces.isEmpty) {
      return [
        NoteValueRecord(quarters: quarters, type: _plainType, dots: 0),
      ];
    }

    return pieces;
  }

  String get _plainType => _values
      .lastWhere(
        (v) => v.dots == 0 && v.quarters >= quarters - eps,
        orElse: () => _values[1],
      )
      .type;

  /// QUIRK: rounded so moments reached by different float sums compare equal.
  double get rounded => (quarters / eps).roundToDouble() * eps;
}
