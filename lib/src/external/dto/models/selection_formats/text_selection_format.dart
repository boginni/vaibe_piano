import 'package:sheet_music/sheet_music.dart';

import '../../../../domain/dto/entities/play_along/selection_export_enum.dart';
import '../../../../domain/dto/entities/play_along/sheet_selection_entity.dart';
import '../../../../domain/dto/entities/play_along/song_entity.dart';
import '../play_along_step_model.dart';
import 'records/labelled_staff_record.dart';
import 'records/named_length_record.dart';
import 'selection_format.dart';

class TextSelectionFormat implements SelectionFormat {
  const TextSelectionFormat();

  static const _letters = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];

  static const _majors = {
    -7: 'C♭',
    -6: 'G♭',
    -5: 'D♭',
    -4: 'A♭',
    -3: 'E♭',
    -2: 'B♭',
    -1: 'F',
    0: 'C',
    1: 'G',
    2: 'D',
    3: 'A',
    4: 'E',
    5: 'B',
    6: 'F♯',
    7: 'C♯',
  };

  static const _minors = {
    -7: 'A♭',
    -6: 'E♭',
    -5: 'B♭',
    -4: 'F',
    -3: 'C',
    -2: 'G',
    -1: 'D',
    0: 'A',
    1: 'E',
    2: 'B',
    3: 'F♯',
    4: 'C♯',
    5: 'G♯',
    6: 'D♯',
    7: 'A♯',
  };

  static const _lengths = [
    NamedLengthRecord(quarters: 4.0, name: 'whole'),
    NamedLengthRecord(quarters: 3.0, name: 'dotted half'),
    NamedLengthRecord(quarters: 2.0, name: 'half'),
    NamedLengthRecord(quarters: 1.5, name: 'dotted quarter'),
    NamedLengthRecord(quarters: 1.0, name: 'quarter'),
    NamedLengthRecord(quarters: 0.75, name: 'dotted eighth'),
    NamedLengthRecord(quarters: 0.5, name: 'eighth'),
    NamedLengthRecord(quarters: 0.375, name: 'dotted sixteenth'),
    NamedLengthRecord(quarters: 0.25, name: 'sixteenth'),
    NamedLengthRecord(quarters: 0.125, name: 'thirty-second'),
  ];

  @override
  SelectionExportEnum get export => SelectionExportEnum.text;

  @override
  String write(SongEntity song, SheetSelectionEntity selection) {
    final score = song.score;
    final beats = score.beatsPerBar;
    final firstBar = _barNumber(selection.from, beats);

    final lastBar = ((selection.until - _sameTime) / beats).floor() + 1;
    final buffer = StringBuffer()
      ..writeln(
        '${song.title}: ${firstBar == lastBar ? 'bar $firstBar' : 'bars $firstBar to $lastBar'}'
        ' (${_placeText(selection.from, beats)} up to, not including, '
        '${_placeText(selection.until, beats)})',
      )
      ..writeln(
        'Key signature: ${_keyText(score.sharps)}. '
        '$beats quarter-note beats a bar, '
        '${song.timing.bpm.round()} quarter notes a minute.',
      )
      ..writeln(
        'Notes are named with their octave (C4 is middle C). Beats count from '
        '1 in each bar; a beat of 2.5 is halfway through beat 2.',
      );

    final staves = _labelledStaves(song, selection.parts);

    final selectionStart = selection.from - _sameTime;
    final selectionEnd = selection.until - _sameTime;

    for (var bar = firstBar; bar <= lastBar; bar++) {
      buffer
        ..writeln()
        ..writeln('Bar $bar');

      for (final labelledStaff in staves) {
        final barElements =
            labelledStaff.staff.measures.elementAtOrNull(bar - 1) ?? [];
        final selectedElements = barElements.where(
          (element) =>
              element.start >= selectionStart && element.start < selectionEnd,
        );
        final lines = [
          for (final element in selectedElements)
            '    ${_placeText(element.start, beats, hasBar: false)}: ${_elementText(element)}',
        ];

        if (lines.isNotEmpty) {
          buffer
            ..writeln('  ${labelledStaff.label}:')
            ..writeAll(lines.map((l) => '$l\n'));
        }
      }
    }

    return buffer.toString();
  }

  static const _sameTime = 1e-6;

  static List<LabelledStaffRecord> _labelledStaves(
    SongEntity song,
    Set<String> parts,
  ) {
    final hands = PlayAlongStepModel.staffHands(song.score);

    final hasPartNames = parts.length > 1;

    final labelledStaves = <LabelledStaffRecord>[];

    for (var i = 0; i < song.score.staves.length; i++) {
      final staff = song.score.staves[i];
      final isLeftOut =
          parts.contains(staff.part) == false ||
          staff.clef == ClefEnum.percussion;

      if (isLeftOut) {
        continue;
      }

      final staffHand = hands[i];
      final label = [
        if (hasPartNames) staff.name,
        if (staffHand.right && staffHand.left)
          'either hand'
        else
          staffHand.right ? 'right hand' : 'left hand',
        '(${_clefName(staff.clef)} clef)',
      ].join(' ');

      labelledStaves.add(
        LabelledStaffRecord(
          label: label[0].toUpperCase() + label.substring(1),
          staff: staff,
        ),
      );
    }

    return labelledStaves;
  }

  static String _elementText(ScoreElementEntity element) {
    final length = _lengthText(element.duration);

    if (element.rest || element.notes.isEmpty) {
      return '${length.replaceFirst(' note', '-note')} rest';
    }

    final notes = [...element.notes]
      ..sort((a, b) => _pitchOf(a).compareTo(_pitchOf(b)));

    final names = notes.map(_noteName).join(' + ');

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
          for (final note in notes) note.fingering ?? '?',
        ].join(' '),
    ].join(', ');
  }

  static int _pitchOf(ScoreNoteEntity note) =>
      note.octave * 12 + const [0, 2, 4, 5, 7, 9, 11][note.step] + note.alter;

  static String _noteName(ScoreNoteEntity note) {
    final accidental = switch (note.alter) {
      2 => '♯♯',
      1 => '♯',
      -1 => '♭',
      -2 => '♭♭',
      _ => '',
    };

    return '${_letters[note.step]}$accidental${note.octave}';
  }

  static String _lengthText(double quarters) {
    for (final length in _lengths) {
      if ((length.quarters - quarters).abs() < _sameTime) {
        return '${length.name} note';
      }
    }

    final rounded = (quarters * 100).round() / 100;

    return '$rounded beats';
  }

  static int _barNumber(double quarters, int beats) =>
      (quarters / beats + _sameTime).floor() + 1;

  static String _placeText(double quarters, int beats, {bool hasBar = true}) {
    final bar = _barNumber(quarters, beats);
    final beat = quarters - (bar - 1) * beats + 1;
    final shownBeat = (beat - beat.round()).abs() < _sameTime
        ? '${beat.round()}'
        : '${(beat * 1000).round() / 1000}';

    return hasBar ? 'bar $bar beat $shownBeat' : 'beat $shownBeat';
  }

  static String _keyText(int sharps) {
    final count = switch (sharps) {
      0 => 'no sharps or flats',
      1 => '1 sharp',
      -1 => '1 flat',
      > 0 => '$sharps sharps',
      _ => '${-sharps} flats',
    };

    return '$count (${_majors[sharps]} major or ${_minors[sharps]} minor)';
  }

  static String _clefName(ClefEnum clef) => switch (clef) {
    ClefEnum.treble => 'treble',
    ClefEnum.bass => 'bass',
    ClefEnum.bass8vb => 'bass, an octave lower',
    ClefEnum.percussion => 'percussion',
    ClefEnum.alto => 'alto',
  };
}
