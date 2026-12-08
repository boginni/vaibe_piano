import 'package:sheet_music/sheet_music.dart';

import '../../../../domain/dto/entities/selection_export_enum.dart';
import '../../../../domain/dto/entities/sheet_selection_entity.dart';
import '../../../../domain/dto/entities/song_entity.dart';
import '../play_along_step_model.dart';
import 'selection_format.dart';

// The selection as text a person, or a chat assistant, can read: what the
// music is (key, time, tempo), then bar by bar each hand's notes with their
// beat and length. Written in English, with note names in letters (C4 is
// middle C), whatever the app's language.
class TextSelectionFormat implements SelectionFormat {
  const TextSelectionFormat();

  static const _letters = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];

  static const _majors = {
    -7: 'C♭', -6: 'G♭', -5: 'D♭', -4: 'A♭', -3: 'E♭', -2: 'B♭', -1: 'F', //
    0: 'C', 1: 'G', 2: 'D', 3: 'A', 4: 'E', 5: 'B', 6: 'F♯', 7: 'C♯',
  };

  static const _minors = {
    -7: 'A♭', -6: 'E♭', -5: 'B♭', -4: 'F', -3: 'C', -2: 'G', -1: 'D', //
    0: 'A', 1: 'E', 2: 'B', 3: 'F♯', 4: 'C♯', 5: 'G♯', 6: 'D♯', 7: 'A♯',
  };

  static const _lengths = [
    (4.0, 'whole'),
    (3.0, 'dotted half'),
    (2.0, 'half'),
    (1.5, 'dotted quarter'),
    (1.0, 'quarter'),
    (0.75, 'dotted eighth'),
    (0.5, 'eighth'),
    (0.375, 'dotted sixteenth'),
    (0.25, 'sixteenth'),
    (0.125, 'thirty-second'),
  ];

  @override
  SelectionExportEnum get export => SelectionExportEnum.text;

  @override
  String write(SongEntity song, SheetSelectionEntity selection) {
    final score = song.score;
    final beats = score.beatsPerBar;
    final first = _bar(selection.from, beats);
    final last = ((selection.until - _sameTime) / beats).floor() + 1;
    final out = StringBuffer()
      ..writeln(
        '${song.title}: ${first == last ? 'bar $first' : 'bars $first to $last'}'
        ' (${_place(selection.from, beats)} up to, not including, '
        '${_place(selection.until, beats)})',
      )
      ..writeln(
        'Key signature: ${_key(score.sharps)}. '
        '$beats quarter-note beats a bar, '
        '${song.timing.bpm.round()} quarter notes a minute.',
      )
      ..writeln(
        'Notes are named with their octave (C4 is middle C). Beats count from '
        '1 in each bar; a beat of 2.5 is halfway through beat 2.',
      );

    final staves = _staves(song, selection.parts);
    for (var bar = first; bar <= last; bar++) {
      out
        ..writeln()
        ..writeln('Bar $bar');
      for (final (label, staff) in staves) {
        final lines = [
          for (final element in staff.measures.elementAtOrNull(bar - 1) ?? [])
            if (element.start >= selection.from - _sameTime &&
                element.start < selection.until - _sameTime)
              '    ${_place(element.start, beats, withBar: false)}: ${_element(element)}',
        ];
        if (lines.isNotEmpty) {
          out
            ..writeln('  $label:')
            ..writeAll(lines.map((l) => '$l\n'));
        }
      }
    }
    return out.toString();
  }

  static const _sameTime = 1e-6;

  // Each staff to write, named for the hand that plays it.
  static List<(String, ScoreStaffEntity)> _staves(
    SongEntity song,
    Set<String> parts,
  ) {
    final hands = PlayAlongStepModel.staffHands(song.score);
    final named = parts.length > 1;
    return [
      for (final (i, staff) in song.score.staves.indexed)
        if (parts.contains(staff.part) && staff.clef != ClefEnum.percussion)
          (
            [
              if (named) staff.name,
              switch (hands[i]) {
                (true, false) => 'right hand',
                (false, true) => 'left hand',
                _ => 'either hand',
              },
              '(${_clef(staff.clef)} clef)',
            ].join(' '),
            staff,
          ),
    ].map((e) => (e.$1[0].toUpperCase() + e.$1.substring(1), e.$2)).toList();
  }

  static String _element(ScoreElementEntity element) {
    final length = _length(element.duration);
    if (element.rest || element.notes.isEmpty) {
      return '${length.replaceFirst(' note', '-note')} rest';
    }
    final notes = [...element.notes]
      ..sort((a, b) => _pitch(a).compareTo(_pitch(b)));
    final names = notes.map(_name).join(' + ');
    final tied = [
      if (notes.every((n) => n.tiedFromBefore))
        'held on from before (not struck again)'
      else if (notes.any((n) => n.tiedFromBefore))
        'some held on from before',
      if (notes.any((n) => n.tiesForward)) 'tied into the next note',
    ];
    return [
      notes.length > 1 ? 'chord $names' : names,
      length,
      ...tied,
      if (notes.any((n) => n.fingering != null))
        [
          notes.length > 1 ? 'fingers' : 'finger',
          for (final n in notes) n.fingering ?? '?',
        ].join(' '),
    ].join(', ');
  }

  static int _pitch(ScoreNoteEntity n) =>
      n.octave * 12 + const [0, 2, 4, 5, 7, 9, 11][n.step] + n.alter;

  static String _name(ScoreNoteEntity n) {
    final accidental = switch (n.alter) {
      2 => '♯♯',
      1 => '♯',
      -1 => '♭',
      -2 => '♭♭',
      _ => '',
    };
    return '${_letters[n.step]}$accidental${n.octave}';
  }

  static String _length(double quarters) {
    for (final (length, name) in _lengths) {
      if ((length - quarters).abs() < _sameTime) {
        return '$name note';
      }
    }
    final rounded = (quarters * 100).round() / 100;
    return '$rounded beats';
  }

  static int _bar(double quarters, int beats) =>
      (quarters / beats + _sameTime).floor() + 1;

  static String _place(double quarters, int beats, {bool withBar = true}) {
    final bar = _bar(quarters, beats);
    final beat = quarters - (bar - 1) * beats + 1;
    final shown = (beat - beat.round()).abs() < _sameTime
        ? '${beat.round()}'
        : '${(beat * 1000).round() / 1000}';
    return withBar ? 'bar $bar beat $shown' : 'beat $shown';
  }

  static String _key(int sharps) {
    final count = switch (sharps) {
      0 => 'no sharps or flats',
      1 => '1 sharp',
      -1 => '1 flat',
      > 0 => '$sharps sharps',
      _ => '${-sharps} flats',
    };
    return '$count (${_majors[sharps]} major or ${_minors[sharps]} minor)';
  }

  static String _clef(ClefEnum clef) => switch (clef) {
    ClefEnum.treble => 'treble',
    ClefEnum.bass => 'bass',
    ClefEnum.bass8vb => 'bass, an octave lower',
    ClefEnum.percussion => 'percussion',
  };
}
