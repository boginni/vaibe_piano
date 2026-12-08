import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/fingering_request_mode_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sheet_selection_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_entity.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_request_model.dart';

import '../../../../fixtures/song_fixture.dart';

ScoreElementEntity _el(double start, double duration, List<String> notes) =>
    ScoreElementEntity(
      start: start,
      offset: start % 4,
      duration: duration,
      type: 'eighth',
      dots: 0,
      rest: notes.isEmpty,
      notes: [
        for (final n in notes)
          ScoreNoteEntity(
            step: 'CDEFGAB'.indexOf(n[0]),
            octave: int.parse(n[n.length - 1]),
            alter: n.contains('b') ? -1 : 0,
            accidental: '',
            tie: TieEnum.none,
          ),
      ],
    );

// The passage of the request's own example: a sixteenth on beat 4.75 of
// bar 7, then two beats of six notes each, a rest and a dotted pair.
SongEntity _passage() {
  const sixth = 1 / 6;
  final notes = ['G5', 'Bb5', 'E5', 'G5', 'Bb5', 'E5'];
  final next = ['F5', 'A5', 'D5', 'F5', 'A5', 'D5'];
  return SongEntity(
    title: 'Passage',
    timing: const TimingEntity(bpm: 90, beatsPerBar: 4, lead: 0, steady: true),
    score: ScoreEntity(
      sharps: -1,
      beatsPerBar: 4,
      bars: 8,
      groups: const [
        [0],
      ],
      staves: [
        ScoreStaffEntity(
          part: 'piano',
          name: 'Piano',
          abbreviation: 'Pno.',
          clef: ClefEnum.treble,
          measures: [
            for (var b = 0; b < 6; b++) <ScoreElementEntity>[],
            [
              _el(24, 3.75, const []),
              _el(27.75, 0.25, const ['A5']),
            ],
            [
              for (final (i, n) in notes.indexed)
                _el(28 + i * sixth, sixth, [n]),
              for (final (i, n) in next.indexed)
                _el(29 + i * sixth, sixth, [n]),
              _el(30, 0.5, const []),
              _el(30.5, 0.375, const ['C5']),
              _el(30.875, 0.125, const ['D5']),
              _el(31, 1, const ['C4', 'E4', 'G4']),
            ],
          ],
        ),
      ],
    ),
  );
}

void main() {
  FingeringRequestModel request(
    SongEntity song, {
    double from = 0,
    double until = 32,
    bool right = true,
    bool left = true,
    FingeringRequestModeEnum mode = FingeringRequestModeEnum.normal,
    bool explain = false,
  }) => FingeringRequestModel.fromSong(
    '/a.mxl',
    song,
    SheetSelectionEntity(from: from, until: until, parts: const {'piano'}),
    right: right,
    left: left,
    mode: mode,
    explain: explain,
  );

  test(
    'given the passage of the compact format example '
    'when it is written '
    'then beats split evenly need no lengths, and the rest do',
    () {
      final lines = request(_passage()).lines;

      expect(
        [for (final l in lines) '${l.hand} ${l.place}: ${l.notes}'],
        [
          'RH 7.4.75: A5(1/4)',
          'RH 8.1: G5 Bb5 E5 G5 Bb5 E5',
          'RH 8.2: F5 A5 D5 F5 A5 D5',
          'RH 8.3.5: C5(3/8) D5(1/8)',
          'RH 8.4: C4+E4+G4',
        ],
      );
      expect(lines.last.items.single.pitches, [60, 64, 67]);
    },
  );

  test(
    'given six notes a beat stored rounded (starts of 1.167, lengths of 0.17) '
    'when they are written '
    'then they are even, with no lengths, and odd ones get simple fractions',
    () {
      final notes = ['G5', 'Bb5', 'E5', 'G5', 'Bb5', 'E5'];
      final song = SongEntity(
        title: 'Rounded',
        timing: const TimingEntity(
          bpm: 90,
          beatsPerBar: 4,
          lead: 0,
          steady: true,
        ),
        score: ScoreEntity(
          sharps: -1,
          beatsPerBar: 4,
          bars: 1,
          groups: const [
            [0],
          ],
          staves: [
            ScoreStaffEntity(
              part: 'piano',
              name: 'Piano',
              abbreviation: 'Pno.',
              clef: ClefEnum.treble,
              measures: [
                [
                  for (final (i, n) in notes.indexed)
                    _el(((i / 6) * 1000).round() / 1000, 0.17, [n]),
                  _el(1, 0.333, const ['C5']),
                  _el(1.333, 0.667, const ['D5']),
                  _el(1.999, 1, const ['E5']),
                ],
              ],
            ),
          ],
        ),
      );

      final req = request(song, until: 4);

      expect(
        [for (final l in req.lines) '${l.place}: ${l.notes}'],
        [
          '1.1: G5 Bb5 E5 G5 Bb5 E5',
          '1.2: C5(1/3) D5(2/3)',
          '1.3: E5',
        ],
      );
      expect(req.write(), contains('Key 1 flat, 4/4, q=90.'));
    },
  );

  test(
    'given the fixture, with a chord tied into bar 2 '
    'when both hands are asked for, with explanation '
    'then each hand has its section, held notes are left out',
    () {
      final text = request(songFixture(), until: 8, explain: true).write();

      expect(
        text,
        contains(
          'PIECE: Fixture, bars 1-2. Key no sharps or flats, 4/4, q=120.',
        ),
      );
      expect(
        text,
        contains(
          '\nRH\n1.1: C4\n1.2: D4\n1.3: E4+G4(2)\n'
          '\nLH\n1.1: C3(4)\n2.1: G2(2)\n',
        ),
      );
      expect(text, contains('explain hand positions'));
      expect(text, contains('RH 8.1: 3 5 1 3 5 1'));
      expect(text, isNot(contains('G5=3')));
    },
  );

  test(
    'given the left hand only, in safe mode '
    'when it is written '
    'then there is no right hand section and the answer names its notes',
    () {
      final text = request(
        songFixture(),
        until: 8,
        right: false,
        mode: FingeringRequestModeEnum.safe,
      ).write();

      expect(text, isNot(contains('\nRH\n')));
      expect(text, contains('\nLH\n1.1: C3(4)'));
      expect(text, contains('No explanation.'));
      expect(text, contains('C4+E4+G4=1+3+5'));
    },
  );

  test(
    'given a request kept '
    'when it is read back '
    'then it is the same request',
    () {
      final kept = request(songFixture(), until: 8);

      final read = FingeringRequestModel.fromJson(kept.toJson());

      expect(read.write(), kept.write());
      expect(
        read.lines.first.items.first.keys,
        kept.lines.first.items.first.keys,
      );
    },
  );
}
