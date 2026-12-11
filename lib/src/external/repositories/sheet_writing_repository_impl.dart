import 'dart:math' as math;

import 'package:sheet_music/sheet_music.dart';

import '../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../../domain/repositories/sheet_writing_repository.dart';

class SheetWritingRepositoryImpl implements SheetWritingRepository {
  const SheetWritingRepositoryImpl();

  static const part = 'played';
  static const _eps = 1e-6;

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

  @override
  ScoreEntity blank(InstrumentViewEnum instrument, {required int beatsPerBar}) {
    ScoreStaffEntity staff(ClefEnum clef) => ScoreStaffEntity(
      part: part,
      name: '',
      abbreviation: '',
      clef: clef,
      measures: const [],
    );
    final staves = switch (instrument) {
      InstrumentViewEnum.piano => [
        staff(ClefEnum.treble),
        staff(ClefEnum.bass),
      ],
      InstrumentViewEnum.violin => [staff(ClefEnum.treble)],
      InstrumentViewEnum.viola => [staff(ClefEnum.alto)],
    };
    return ScoreEntity(
      sharps: 0,
      beatsPerBar: beatsPerBar,
      bars: 0,
      staves: staves,
      groups: [
        if (staves.length > 1) [for (var i = 0; i < staves.length; i++) i],
      ],
    );
  }

  @override
  ScoreEntity withBars(ScoreEntity score, int bars) => bars <= score.bars
      ? score
      : ScoreEntity(
          sharps: score.sharps,
          beatsPerBar: score.beatsPerBar,
          bars: bars,
          staves: score.staves,
          groups: score.groups,
        );

  @override
  ScoreEntity write(
    ScoreEntity score,
    List<PlayedNoteEntity> chord, {
    required double grid,
    List<PlayedNoteEntity> later = const [],
  }) {
    if (chord.isEmpty) {
      return score;
    }
    double round(double q) => (q / grid).round() * grid;
    final start = round(chord.map((n) => n.start).reduce(math.min));
    final end = math.max(
      start + grid,
      round(chord.map((n) => n.end).reduce(math.max)),
    );
    final byStaff = <int, List<int>>{};
    for (final played in chord) {
      final notes = byStaff.putIfAbsent(
        _staffOf(score, played.note),
        () => [],
      );
      if (!notes.contains(played.note)) {
        notes.add(played.note);
      }
    }
    var written = score;
    for (final MapEntry(key: staff, value: notes) in byStaff.entries) {
      var until = end;
      for (final next in later) {
        final at = round(next.start);
        if (at > start + _eps && _staffOf(score, next.note) == staff) {
          until = math.min(until, at);
        }
      }
      written = _writeOn(written, staff, notes..sort(), start, until);
    }
    return written;
  }

  static int _staffOf(ScoreEntity score, int note) =>
      score.staves.length > 1 && note < 60 ? 1 : 0;

  static ScoreEntity _writeOn(
    ScoreEntity score,
    int staff,
    List<int> notes,
    double start,
    double end,
  ) {
    final bar = score.beatsPerBar.toDouble();
    final pieces = <(double, double, String, int)>[];
    var at = start;
    while (at < end - _eps) {
      final barEnd = ((at / bar).floor() + 1) * bar;
      final left = math.min(end, barEnd) - at;
      final value = _values.firstWhere(
        (v) => v.$1 <= left + _eps,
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
      final barIndex = (from / bar + _eps).floor();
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
        if (element.start >= at - _eps) {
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
