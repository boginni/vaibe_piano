import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

import 'records/note_value_record.dart';
import 'records/spelled_pitch_record.dart';
import 'records/written_piece_record.dart';

/// The notes played, as they are written on a staff.
class WrittenChordModel {
  const WrittenChordModel({
    required this.staff,
    required this.notes,
    required this.start,
    required this.end,
  });

  final int staff;
  final List<int> notes;
  final double start;
  final double end;

  static const part = 'played';
  static const sameTime = 1e-6;

  /// Note values in quarters, longest first, with their type and dots.
  static const _values = <NoteValueRecord>[
    NoteValueRecord(quarters: 4, type: 'whole', dots: 0),
    NoteValueRecord(quarters: 3, type: 'half', dots: 1),
    NoteValueRecord(quarters: 2, type: 'half', dots: 0),
    NoteValueRecord(quarters: 1.5, type: 'quarter', dots: 1),
    NoteValueRecord(quarters: 1, type: 'quarter', dots: 0),
    NoteValueRecord(quarters: 0.75, type: 'eighth', dots: 1),
    NoteValueRecord(quarters: 0.5, type: 'eighth', dots: 0),
    NoteValueRecord(quarters: 0.375, type: '16th', dots: 1),
    NoteValueRecord(quarters: 0.25, type: '16th', dots: 0),
    NoteValueRecord(quarters: 0.125, type: '32nd', dots: 0),
  ];

  /// Each pitch class as a step of C major and its alteration, sharps up.
  static const _spelling = <SpelledPitchRecord>[
    SpelledPitchRecord(diatonic: 0, alter: 0),
    SpelledPitchRecord(diatonic: 0, alter: 1),
    SpelledPitchRecord(diatonic: 1, alter: 0),
    SpelledPitchRecord(diatonic: 1, alter: 1),
    SpelledPitchRecord(diatonic: 2, alter: 0),
    SpelledPitchRecord(diatonic: 3, alter: 0),
    SpelledPitchRecord(diatonic: 3, alter: 1),
    SpelledPitchRecord(diatonic: 4, alter: 0),
    SpelledPitchRecord(diatonic: 4, alter: 1),
    SpelledPitchRecord(diatonic: 5, alter: 0),
    SpelledPitchRecord(diatonic: 5, alter: 1),
    SpelledPitchRecord(diatonic: 6, alter: 0),
  ];

  static int staffOf(ScoreEntity score, int note) =>
      score.staves.length > 1 && note < 60 ? 1 : 0;

  ScoreEntity writeOn(ScoreEntity score) {
    final bar = score.beatsPerBar.toDouble();

    final pieces = <WrittenPieceRecord>[];

    var position = start;

    while (position < end - sameTime) {
      final barEnd = ((position / bar).floor() + 1) * bar;
      final remainingLength = math.min(end, barEnd) - position;
      final noteValue = _values.firstWhere(
        (v) => v.quarters <= remainingLength + sameTime,
        orElse: () => _values.last,
      );

      pieces.add(WrittenPieceRecord(start: position, value: noteValue));

      position += noteValue.quarters;
    }

    var writtenScore = score;

    for (var i = 0; i < pieces.length; i++) {
      final pieceStart = pieces[i].start;

      final noteValue = pieces[i].value;
      final TieEnum tie;

      if (pieces.length == 1) {
        tie = TieEnum.none;
      } else if (i == 0) {
        tie = TieEnum.start;
      } else if (i == pieces.length - 1) {
        tie = TieEnum.stop;
      } else {
        tie = TieEnum.continued;
      }

      final barIndex = (pieceStart / bar + sameTime).floor();
      final barStart = barIndex * bar;

      writtenScore = writtenScore.withElement(
        staff,
        ScoreElementEntity(
          start: pieceStart,
          offset: pieceStart - barStart,
          duration: noteValue.quarters,
          type: noteValue.type,
          dots: noteValue.dots,
          rest: false,
          notes: [
            for (final note in notes)
              _writtenNote(
                writtenScore.staves[staff],
                barIndex,
                pieceStart,
                note,
                tie,
              ),
          ],
        ),
      );
    }

    return writtenScore;
  }

  ScoreNoteEntity _writtenNote(
    ScoreStaffEntity writtenStaff,
    int bar,
    double noteStart,
    int note,
    TieEnum tie,
  ) {
    final spelledPitch = _spelling[note % 12];
    final step = spelledPitch.diatonic;

    final alter = spelledPitch.alter;

    final octave = note ~/ 12 - 1;
    final diatonic = octave * 7 + step;
    var accidental = '';

    if (tie == TieEnum.none || tie == TieEnum.start) {
      var currentAlter = 0;

      for (final element
          in writtenStaff.measures.elementAtOrNull(bar) ?? const []) {
        if (element.start >= noteStart - sameTime) {
          break;
        }

        for (final earlierNote in element.notes) {
          if (earlierNote.diatonic == diatonic) {
            currentAlter = earlierNote.alter;
          }
        }
      }

      if (currentAlter != alter) {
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
