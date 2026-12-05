import 'package:sheet_music/sheet_music.dart';

import '../../../../domain/dto/entities/fingering_request_mode.dart';
import '../../../../domain/dto/entities/sheet_selection_entity.dart';
import '../../../../domain/dto/entities/song_entity.dart';
import '../play_along_step_model.dart';
import 'fingering_score_model.dart';

// One note or chord struck: what an answer gives a finger (a chord, one per
// note). `keys` and `pitches` go lowest first.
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

// One line of the request, `bar.beat: notes`, under its hand.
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
          for (final item in json['items'] as List)
            FingeringItemModel.fromJson(item as Map<String, dynamic>),
        ],
      );

  final String hand;

  // bar.beat, as 8.1 or 7.4.75.
  final String place;

  // As written in the request: G5 Bb5 E5, or C4(1/2) r(1/2).
  final String notes;

  final List<FingeringItemModel> items;

  // What starts its answer line: RH 8.1.
  String get answerKey => '$hand $place';

  Map<String, dynamic> toJson() => {
    'hand': hand,
    'place': place,
    'notes': notes,
    'items': [for (final item in items) item.toJson()],
  };
}

// A fingering request in the compact format: the notes of a selection line
// by line, a beat (a quarter note) at a time, and how to answer. Kept to
// check the answer against (FingeringAnswerModel).
class FingeringRequestModel {
  const FingeringRequestModel({
    required this.path,
    required this.title,
    required this.details,
    required this.mode,
    required this.explain,
    required this.lines,
  });

  factory FingeringRequestModel.fromJson(Map<String, dynamic> json) =>
      FingeringRequestModel(
        path: json['path'] as String,
        title: json['title'] as String,
        details: json['details'] as String,
        mode: FingeringRequestMode.values.byName(json['mode'] as String),
        explain: json['explain'] as bool,
        lines: [
          for (final line in json['lines'] as List)
            FingeringLineModel.fromJson(line as Map<String, dynamic>),
        ],
      );

  // The song file it was asked for.
  final String path;

  final String title;

  // Key, time and tempo, for the PIECE line.
  final String details;

  final FingeringRequestMode mode;
  final bool explain;
  final List<FingeringLineModel> lines;

  static const _sameTime = 1e-6;

  Map<String, dynamic> toJson() => {
    'path': path,
    'title': title,
    'details': details,
    'mode': mode.name,
    'explain': explain,
    'lines': [for (final line in lines) line.toJson()],
  };

  // The same request for only `lines`, in safe mode, without explanation.
  FingeringRequestModel retry(List<FingeringLineModel> lines) =>
      FingeringRequestModel(
        path: path,
        title: title,
        details: details,
        mode: FingeringRequestMode.safe,
        explain: false,
        lines: lines,
      );

  factory FingeringRequestModel.fromSong(
    String path,
    SongEntity song,
    SheetSelectionEntity selection, {
    required bool right,
    required bool left,
    required FingeringRequestMode mode,
    required bool explain,
  }) {
    final score = song.score;
    final hands = PlayAlongStepModel.staffHands(score);
    final lines = <FingeringLineModel>[];
    final used = <String, int>{};
    for (final (s, staff) in score.staves.indexed) {
      final (r, l) = hands[s];
      if (!selection.parts.contains(staff.part) ||
          staff.clef == ClefEntity.percussion ||
          !((r && right) || (l && left))) {
        continue;
      }
      final base = r && right ? 'RH' : 'LH';
      final count = used[base] = (used[base] ?? 0) + 1;
      final hand = count == 1 ? base : '$base-$count';
      lines.addAll(_lines(score, s, hand, selection));
    }
    return FingeringRequestModel(
      path: path,
      title: song.title,
      details:
          'Key ${_key(score.sharps)}, '
          '${score.beatsPerBar}/4, q=${song.timing.bpm.round()}.',
      mode: mode,
      explain: explain,
      lines: lines,
    );
  }

  // The staff's elements from the selection, a line per beat: each starts
  // at a struck note and takes what else starts before the next beat.
  static List<FingeringLineModel> _lines(
    ScoreEntity score,
    int s,
    String hand,
    SheetSelectionEntity selection,
  ) {
    final staff = score.staves[s];
    final elements = [
      for (final bar in staff.measures)
        for (final el in bar)
          if (el.start >= selection.from - _sameTime &&
              el.start < selection.until - _sameTime)
            el,
    ]..sort((a, b) => a.start.compareTo(b.start));
    final lines = <FingeringLineModel>[];
    var i = 0;
    while (i < elements.length) {
      if (!_struck(elements[i])) {
        i++;
        continue;
      }
      final start = elements[i].start;
      final nextBeat = (start + _sameTime).floor() + 1;
      final group = <ScoreElementEntity>[];
      while (i < elements.length && elements[i].start < nextBeat - _sameTime) {
        group.add(elements[i++]);
      }
      while (!_struck(group.last)) {
        group.removeLast();
      }
      lines.add(_line(score, s, hand, group));
    }
    return lines;
  }

  static bool _struck(ScoreElementEntity el) =>
      !el.rest && el.notes.any((n) => !n.tiedFromBefore);

  static FingeringLineModel _line(
    ScoreEntity score,
    int s,
    String hand,
    List<ScoreElementEntity> group,
  ) {
    final start = group.first.start;
    final duration = group.first.duration;
    // Evenly across the one beat it starts on: no lengths needed.
    final even =
        (start - start.roundToDouble()).abs() < _sameTime &&
        group.every(_struck) &&
        group.every((el) => (el.duration - duration).abs() < _sameTime) &&
        (group.last.end - start - 1).abs() < _sameTime &&
        _contiguous(group);
    final words = <String>[];
    final items = <FingeringItemModel>[];
    for (final (i, el) in group.indexed) {
      if (i > 0 && !even) {
        final gap = el.start - group[i - 1].end;
        if (gap > _sameTime) {
          words.add('r(${_fraction(gap)})');
        }
      }
      final length = even ? '' : '(${_fraction(el.duration)})';
      if (!_struck(el)) {
        words.add('r$length');
        continue;
      }
      final notes =
          [
            for (final n in el.notes)
              if (!n.tiedFromBefore) n,
          ]..sort(
            (a, b) => FingeringScoreModel.writtenPitch(
              a,
            ).compareTo(FingeringScoreModel.writtenPitch(b)),
          );
      words.add('${notes.map(_name).join('+')}$length');
      items.add(
        FingeringItemModel(
          keys: [
            for (final n in notes) FingeringScoreModel.key(s, el.start, n),
          ],
          pitches: [for (final n in notes) FingeringScoreModel.writtenPitch(n)],
        ),
      );
    }
    return FingeringLineModel(
      hand: hand,
      place: _place(start, score.beatsPerBar),
      notes: words.join(' '),
      items: items,
    );
  }

  static bool _contiguous(List<ScoreElementEntity> group) {
    for (var i = 1; i < group.length; i++) {
      if ((group[i].start - group[i - 1].end).abs() > _sameTime) {
        return false;
      }
    }
    return true;
  }

  static int bar(double quarters, int beats) =>
      (quarters / beats + _sameTime).floor() + 1;

  static String _place(double quarters, int beats) {
    final b = bar(quarters, beats);
    return '$b.${_number(quarters - (b - 1) * beats + 1)}';
  }

  static String _number(double value) =>
      (value - value.round()).abs() < _sameTime
      ? '${value.round()}'
      : '${(value * 1000).round() / 1000}';

  static const _denominators = [1, 2, 3, 4, 6, 8, 12, 16, 24, 32, 48];

  static String _fraction(double beats) {
    for (final d in _denominators) {
      final n = (beats * d).round();
      if ((beats * d - n).abs() < 1e-3 && n > 0) {
        final g = n.gcd(d);
        return d ~/ g == 1 ? '${n ~/ g}' : '${n ~/ g}/${d ~/ g}';
      }
    }
    return _number(beats);
  }

  static String _name(ScoreNoteEntity n) {
    final accidental = switch (n.alter) {
      2 => '##',
      1 => '#',
      -1 => 'b',
      -2 => 'bb',
      _ => '',
    };
    return '${'CDEFGAB'[n.step]}$accidental${n.octave}';
  }

  static const _majors = {
    -7: 'Cb', -6: 'Gb', -5: 'Db', -4: 'Ab', -3: 'Eb', -2: 'Bb', -1: 'F', //
    0: 'C', 1: 'G', 2: 'D', 3: 'A', 4: 'E', 5: 'B', 6: 'F#', 7: 'C#',
  };

  static const _minors = {
    -7: 'Ab', -6: 'Eb', -5: 'Bb', -4: 'F', -3: 'C', -2: 'G', -1: 'D', //
    0: 'A', 1: 'E', 2: 'B', 3: 'F#', 4: 'C#', 5: 'G#', 6: 'D#', 7: 'A#',
  };

  static String _key(int sharps) =>
      '${_majors[sharps]} major / ${_minors[sharps]} minor';

  // The prompt to paste into the chat.
  String write() {
    final bars = lines.map(
      (l) => int.parse(l.place.split('.').first),
    );
    final first = bars.isEmpty ? 1 : bars.reduce((a, b) => a < b ? a : b);
    final last = bars.isEmpty ? 1 : bars.reduce((a, b) => a > b ? a : b);
    final out = StringBuffer()
      ..writeln(
        'Piano fingering request. This uses a compact format to save tokens. '
        'Read the rules, then answer in the same compact format.',
      )
      ..writeln()
      ..writeln(
        'PIECE: $title, bars $first-$last. $details',
      )
      ..writeln()
      ..writeln(_inputFormat);
    String? hand;
    for (final line in lines) {
      if (line.hand != hand) {
        hand = line.hand;
        out
          ..writeln()
          ..writeln(hand);
      }
      out.writeln('${line.place}: ${line.notes}');
    }
    out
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
        FingeringRequestMode.normal => _normal,
        FingeringRequestMode.safe => _safe,
      });
    return out.toString();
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
