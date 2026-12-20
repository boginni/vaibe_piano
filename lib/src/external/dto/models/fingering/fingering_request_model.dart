import 'package:sheet_music/sheet_music.dart';

import '../../../../domain/dto/entities/play_along/fingering_request_mode_enum.dart';
import '../../../../domain/dto/entities/play_along/sheet_selection_entity.dart';
import '../../../../domain/dto/entities/play_along/song_entity.dart';
import '../play_along_step_model.dart';
import 'fingering_score_model.dart';

class FingeringItemModel {
  const FingeringItemModel({required this.keys, required this.pitches});

  factory FingeringItemModel.fromJson(Map<String, dynamic> json) =>
      FingeringItemModel(
        keys: (json['keys'] as List).cast<String>(),
        pitches: (json['pitches'] as List).cast<int>(),
      );

  final List<String> keys;
  final List<int> pitches;

  Map<String, dynamic> toJson() => {'keys': keys, 'pitches': pitches};
}

class FingeringLineModel {
  const FingeringLineModel({
    required this.hand,
    required this.place,
    required this.notes,
    required this.items,
  });

  factory FingeringLineModel.fromJson(Map<String, dynamic> json) =>
      FingeringLineModel(
        hand: json['hand'] as String,
        place: json['place'] as String,
        notes: json['notes'] as String,
        items: [
          for (final itemJson in json['items'] as List)
            FingeringItemModel.fromJson(itemJson as Map<String, dynamic>),
        ],
      );

  final String hand;

  final String place;

  final String notes;

  final List<FingeringItemModel> items;

  String get answerKey => '$hand $place';

  Map<String, dynamic> toJson() => {
    'hand': hand,
    'place': place,
    'notes': notes,
    'items': [for (final fingeringItem in items) fingeringItem.toJson()],
  };
}

class FingeringRequestModel {
  const FingeringRequestModel({
    required this.path,
    required this.title,
    required this.details,
    required this.mode,
    required this.explain,
    required this.lines,
    this.isRetry = false,
  });

  factory FingeringRequestModel.fromJson(Map<String, dynamic> json) =>
      FingeringRequestModel(
        path: json['path'] as String,
        title: json['title'] as String,
        details: json['details'] as String,
        mode: FingeringRequestModeEnum.values.byName(json['mode'] as String),
        explain: json['explain'] as bool,
        lines: [
          for (final line in json['lines'] as List)
            FingeringLineModel.fromJson(line as Map<String, dynamic>),
        ],
        isRetry: json['isRetry'] as bool? ?? false,
      );

  final String path;

  final String title;

  final String details;

  final FingeringRequestModeEnum mode;
  final bool explain;
  final List<FingeringLineModel> lines;

  final bool isRetry;

  static const _sameTime = 1e-6;

  static const _rounding = 0.01;

  Map<String, dynamic> toJson() => {
    'path': path,
    'title': title,
    'details': details,
    'mode': mode.name,
    'explain': explain,
    'lines': [for (final line in lines) line.toJson()],
    'isRetry': isRetry,
  };

  FingeringRequestModel retry(List<FingeringLineModel> lines) =>
      FingeringRequestModel(
        path: path,
        title: title,
        details: details,
        mode: FingeringRequestModeEnum.safe,
        explain: false,
        lines: lines,
        isRetry: true,
      );

  factory FingeringRequestModel.fromSong(
    String path,
    SongEntity song,
    SheetSelectionEntity selection, {
    required bool isRightHand,
    required bool isLeftHand,
    required FingeringRequestModeEnum mode,
    required bool explain,
  }) {
    final score = song.score;
    final hands = PlayAlongStepModel.staffHands(score);

    final lines = <FingeringLineModel>[];

    final handCounts = <String, int>{};

    for (var i = 0; i < score.staves.length; i++) {
      final staff = score.staves[i];

      final isRightHandStaff = hands[i].right;
      final isHandAsked =
          (isRightHandStaff && isRightHand) || (hands[i].left && isLeftHand);
      final isLeftOut =
          selection.parts.contains(staff.part) == false ||
          staff.clef == ClefEnum.percussion ||
          isHandAsked == false;

      if (isLeftOut) {
        continue;
      }

      final base = isRightHandStaff && isRightHand ? 'RH' : 'LH';
      final count = handCounts[base] = (handCounts[base] ?? 0) + 1;
      final hand = count == 1 ? base : '$base-$count';

      lines.addAll(_linesOfStaff(score, i, hand, selection));
    }

    return FingeringRequestModel(
      path: path,
      title: song.title,
      details:
          'Key ${_keyName(score.sharps)}, '
          '${score.beatsPerBar}/4, q=${song.timing.bpm.round()}.',
      mode: mode,
      explain: explain,
      lines: lines,
    );
  }

  static List<FingeringLineModel> _linesOfStaff(
    ScoreEntity score,
    int staffIndex,
    String hand,
    SheetSelectionEntity selection,
  ) {
    final staff = score.staves[staffIndex];
    final selectionStart = selection.from - _sameTime;
    final selectionEnd = selection.until - _sameTime;

    bool isSelected(ScoreElementEntity element) =>
        element.start >= selectionStart && element.start < selectionEnd;

    final elements =
        staff.measures.expand((bar) => bar).where(isSelected).toList()
          ..sort((a, b) => a.start.compareTo(b.start));

    final lines = <FingeringLineModel>[];

    var i = 0;

    while (i < elements.length) {
      if (_isStruck(elements[i]) == false) {
        i++;
        continue;
      }

      final start = elements[i].start;
      final nextBeat = (start + _rounding).floor() + 1;
      final group = <ScoreElementEntity>[];

      final beatEnd = nextBeat - _rounding;

      while (i < elements.length) {
        final element = elements[i];

        if (element.start >= beatEnd) {
          break;
        }

        group.add(element);
        i++;
      }

      while (!_isStruck(group.last)) {
        group.removeLast();
      }

      lines.add(_lineOf(score, staffIndex, hand, group));
    }

    return lines;
  }

  static bool _isStruck(ScoreElementEntity element) =>
      !element.rest && element.notes.any((n) => !n.tiedFromBefore);

  static FingeringLineModel _lineOf(
    ScoreEntity score,
    int staffIndex,
    String hand,
    List<ScoreElementEntity> group,
  ) {
    final start = group.first.start;

    final each = 1 / group.length;
    final isEven =
        (start - start.roundToDouble()).abs() < _rounding &&
        group.every(_isStruck) &&
        [
          for (var i = 0; i < group.length; i++)
            (group[i].start - start - i * each).abs() < _rounding &&
                (group[i].duration - each).abs() < _rounding,
        ].every((doesFit) => doesFit);

    final words = <String>[];

    final items = <FingeringItemModel>[];

    for (var i = 0; i < group.length; i++) {
      final element = group[i];

      if (i > 0 && isEven == false) {
        final gap = element.start - group[i - 1].end;

        if (gap > _rounding) {
          words.add('r(${_fractionText(gap)})');
        }
      }

      final length = isEven ? '' : '(${_fractionText(element.duration)})';

      if (_isStruck(element) == false) {
        words.add('r$length');
        continue;
      }

      final notes =
          element.notes.where((note) => note.tiedFromBefore == false).toList()
            ..sort(
              (a, b) => FingeringScoreModel.writtenPitch(
                a,
              ).compareTo(FingeringScoreModel.writtenPitch(b)),
            );

      words.add('${notes.map(_noteName).join('+')}$length');
      items.add(
        FingeringItemModel(
          keys: [
            for (final note in notes)
              FingeringScoreModel.key(staffIndex, element.start, note),
          ],
          pitches: [
            for (final note in notes) FingeringScoreModel.writtenPitch(note),
          ],
        ),
      );
    }

    return FingeringLineModel(
      hand: hand,
      place: _barAndBeat(start, score.beatsPerBar),
      notes: words.join(' '),
      items: items,
    );
  }

  static int bar(double quarters, int beats) =>
      ((quarters + _rounding) / beats).floor() + 1;

  static String _barAndBeat(double quarters, int beats) {
    final barNumber = bar(quarters, beats);

    return '$barNumber.${_numberText(quarters - (barNumber - 1) * beats + 1)}';
  }

  static String _numberText(double number) =>
      (number - number.round()).abs() < _rounding / 10
      ? '${number.round()}'
      : '${(number * 1000).round() / 1000}';

  static const _denominators = [1, 2, 3, 4, 6, 8, 12, 16, 24, 32, 48];

  static String _fractionText(double beats) {
    for (final denominator in _denominators) {
      final numerator = (beats * denominator).round();

      final isExactFraction =
          (beats - numerator / denominator).abs() < _rounding;

      if (isExactFraction && numerator > 0) {
        final divisor = numerator.gcd(denominator);

        return denominator ~/ divisor == 1
            ? '${numerator ~/ divisor}'
            : '${numerator ~/ divisor}/${denominator ~/ divisor}';
      }
    }

    return _numberText(beats);
  }

  static String _noteName(ScoreNoteEntity note) {
    final accidental = switch (note.alter) {
      2 => '##',
      1 => '#',
      -1 => 'b',
      -2 => 'bb',
      _ => '',
    };

    return '${'CDEFGAB'[note.step]}$accidental${note.octave}';
  }

  static String _keyName(int sharps) => switch (sharps) {
    0 => 'no sharps or flats',
    1 => '1 sharp',
    -1 => '1 flat',
    > 0 => '$sharps sharps',
    _ => '${-sharps} flats',
  };

  String write() {
    final bars = lines.map(
      (l) => int.parse(l.place.split('.').first),
    );
    final firstBar = bars.isEmpty ? 1 : bars.reduce((a, b) => a < b ? a : b);

    final lastBar = bars.isEmpty ? 1 : bars.reduce((a, b) => a > b ? a : b);
    final buffer = StringBuffer()
      ..writeln(
        'Piano fingering request. This uses a compact format to save tokens. '
        'Read the rules, then answer in the same compact format.',
      )
      ..writeln()
      ..writeln(
        'PIECE: $title, bars $firstBar-$lastBar. $details',
      )
      ..writeln()
      ..writeln(_inputFormat);

    String? hand;

    for (final line in lines) {
      if (line.hand != hand) {
        hand = line.hand;
        buffer
          ..writeln()
          ..writeln(hand);
      }

      buffer.writeln('${line.place}: ${line.notes}');
    }

    buffer
      ..writeln()
      ..writeln(_task)
      ..writeln(
        explain
            ? 'Before FINGERING, explain hand positions, shifts and stretches '
                  'in at most 5 lines.'
            : 'No explanation.',
      )
      ..writeln()
      ..writeln(_outputFormat)
      ..writeln()
      ..write(switch (mode) {
        FingeringRequestModeEnum.normal => _normal,
        FingeringRequestModeEnum.safe => _safe,
      });

    return buffer.toString();
  }

  static const _inputFormat = '''
INPUT FORMAT
- Each line is bar.beat: notes. A beat is always a quarter note, counted from 1 in each bar.
- Notes are a capital letter + optional b or # + octave (C4 = middle C), e.g. Bb4, F#5. Accidentals are written as played; the key signature is already applied.
- With no lengths given, the notes on a line are spread evenly across one beat.
- (n) after a note is its length in beats, as a fraction where needed: (1/3), (3/4), (2). If one note on a line has a length, every note on that line has one, and they are played one after another.
- [over n] before the notes spreads them evenly across n beats instead of 1.
- Chord: notes joined with +, lowest first: C4+E4+G4.
- Rest: r with a length: r(1/2).
- "hold" marks a note held while other notes on another line move over it.
- Only struck notes are listed. Notes tied from earlier are left out.''';

  static const _task = '''
TASK
Suggest fingering for someone learning the piece (1 = thumb ... 5 = little finger). Prefer fingering that keeps repeated patterns consistent, avoids putting the same finger on two different notes in a row, and keeps the hand relaxed.''';

  static const _outputFormat = '''
OUTPUT FORMAT
A line with only FINGERING, then one line for every input line, in the same order. Copy the hand, bar.beat and "hold" marker exactly as in the input. Write nothing after the fingering.''';

  static const _normal = '''
Write only the fingers, one per note, in the same order as the input line:
RH 8.1: 3 5 1 3 5 1
- Rests get no finger.
- Chord: fingers joined with +, lowest note first: 1+3+5.
''';

  static const _safe = '''
Write each note followed by = and its finger, in the same order as the input line:
RH 8.1: G5=3 Bb5=5 E5=1 G5=3 Bb5=5 E5=1
- Leave rests out.
- Chord: notes joined with +, then =, then fingers joined with +: C4+E4+G4=1+3+5.
''';
}
