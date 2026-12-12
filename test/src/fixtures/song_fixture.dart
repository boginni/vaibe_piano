import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_entity.dart';

ScoreElementEntity _element(
  double start,
  double duration,
  List<ScoreNoteEntity> notes,
) => ScoreElementEntity(
  start: start,
  offset: start % 4,
  duration: duration,
  type: 'quarter',
  dots: 0,
  rest: notes.isEmpty,
  notes: notes,
);

ScoreNoteEntity _note(int step, int octave, {TieEnum tie = TieEnum.none}) =>
    ScoreNoteEntity(
      step: step,
      octave: octave,
      alter: 0,
      accidental: '',
      tie: tie,
    );

SongEntity songFixture() => SongEntity(
  title: 'Fixture',
  timing: const TimingEntity(bpm: 120, beatsPerBar: 4, lead: 0, steady: true),
  score: ScoreEntity(
    sharps: 0,
    beatsPerBar: 4,
    bars: 2,
    groups: const [
      [0, 1],
    ],
    staves: [
      ScoreStaffEntity(
        part: 'piano',
        name: 'Piano',
        abbreviation: 'Pno.',
        clef: ClefEnum.treble,
        measures: [
          [
            _element(0, 1, [_note(0, 4)]),
            _element(1, 1, [_note(1, 4)]),
            _element(2, 2, [
              _note(2, 4, tie: TieEnum.start),
              _note(4, 4, tie: TieEnum.start),
            ]),
          ],
          [
            _element(4, 2, [
              _note(2, 4, tie: TieEnum.stop),
              _note(4, 4, tie: TieEnum.stop),
            ]),
            _element(6, 2, const []),
          ],
        ],
      ),
      ScoreStaffEntity(
        part: 'piano',
        name: 'Piano',
        abbreviation: 'Pno.',
        clef: ClefEnum.bass,
        measures: [
          [
            _element(0, 4, [_note(0, 3)]),
          ],
          [
            _element(4, 2, [_note(4, 2)]),
            _element(6, 2, const []),
          ],
        ],
      ),
      ScoreStaffEntity(
        part: 'drums',
        name: 'Drums',
        abbreviation: 'Dr.',
        clef: ClefEnum.percussion,
        measures: [
          [
            _element(0, 1, [_note(3, 4)]),
          ],
          const [],
        ],
      ),
    ],
  ),
);

// Six bars, middle C held through each.
SongEntity longSongFixture() => SongEntity(
  title: 'Long fixture',
  timing: const TimingEntity(bpm: 120, beatsPerBar: 4, lead: 0, steady: true),
  score: ScoreEntity(
    sharps: 0,
    beatsPerBar: 4,
    bars: 6,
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
          for (var bar = 0; bar < 6; bar++)
            [
              _element(bar * 4, 4, [_note(0, 4)]),
            ],
        ],
      ),
    ],
  ),
);
