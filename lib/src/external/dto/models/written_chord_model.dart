import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

// The notes played, as they are written on a staff.
abstract final class WrittenChordModel {
  static const part = 'played';
  static const sameTime = 1e-6;

  // Note values in quarters, longest first, with their type and dots.
  static const _values = <(double, String, int)>[
    (4, 'whole', 0),
    (3, 'half', 1),
    (2, 'half', 0),
    (1.5, 'quarter', 1),
    (1, 'quarter', 0),
    (0.75, 'eighth', 1),
    (0.5, 'eighth', 0),
    (0.375, '16th', 1),
    (0.25, '16th', 0),
    (0.125, '32nd', 0),
  ];

  // Each pitch class as a step of C major and its alteration, sharps up.
  static const _spelling = <(int, int)>[
    (0, 0), (0, 1), (1, 0), (1, 1), (2, 0), (3, 0), //
    (3, 1), (4, 0), (4, 1), (5, 0), (5, 1), (6, 0),
  ];

  static int staffOf(ScoreEntity score, int note) =>
      score.staves.length > 1 && note < 60 ? 1 : 0;

  static ScoreEntity writeChord(
    ScoreEntity score,
    int staff,
    List<int> notes,
    double start,
    double end,
  ) {
    final bar = score.beatsPerBar.toDouble();
    final pieces = <(double, double, String, int)>[];
    var at = start;
    while (at < end - sameTime) {
      final barEnd = ((at / bar).floor() + 1) * bar;
      final left = math.min(end, barEnd) - at;
      final value = _values.firstWhere(
        (v) => v.$1 <= left + sameTime,
        orElse: () => _values.last,
      );
      pieces.add((at, value.$1, value.$2, value.$3));
      at += value.$1;
    }
    var written = score;
    for (final (i, (from, length, type, dots)) in pieces.indexed) {
      final tie = pieces.length == 1
          ? TieEnum.none
          : i == 0
          ? TieEnum.start
          : i == pieces.length - 1
          ? TieEnum.stop
          : TieEnum.continued;
      final barIndex = (from / bar + sameTime).floor();
      final barStart = barIndex * bar;
      written = written.withElement(
        staff,
        ScoreElementEntity(
          start: from,
          offset: from - barStart,
          duration: length,
          type: type,
          dots: dots,
          rest: false,
          notes: [
            for (final note in notes)
              _note(written.staves[staff], barIndex, from, note, tie),
          ],
        ),
      );
    }
    return written;
  }

  static ScoreNoteEntity _note(
    ScoreStaffEntity staff,
    int bar,
    double at,
    int note,
    TieEnum tie,
  ) {
    final (step, alter) = _spelling[note % 12];
    final octave = note ~/ 12 - 1;
    final diatonic = octave * 7 + step;
    var accidental = '';
    if (tie == TieEnum.none || tie == TieEnum.start) {
      var current = 0;
      for (final element in staff.measures.elementAtOrNull(bar) ?? const []) {
        if (element.start >= at - sameTime) {
          break;
        }
        for (final n in element.notes) {
          if (n.diatonic == diatonic) {
            current = n.alter;
          }
        }
      }
      if (current != alter) {
        accidental = alter == 1 ? '#' : 'n';
      }
    }
    return ScoreNoteEntity(
      step: step,
      octave: octave,
      alter: alter,
      accidental: accidental,
      tie: tie,
    );
  }
}
