import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_entity.dart';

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

ScoreNoteEntity _note(int step, int octave, {TieEntity tie = TieEntity.none}) =>
    ScoreNoteEntity(
      step: step,
      octave: octave,
      alter: 0,
      accidental: '',
      tie: tie,
    );

// Two bars of 4/4 at 120 BPM. The piano (a grand staff) plays C4 over C3,
// D4, then E4-G4 tied into bar 2 over a G2; drums hit on the first beat.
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
        clef: ClefEntity.treble,
        measures: [
          [
            _element(0, 1, [_note(0, 4)]),
            _element(1, 1, [_note(1, 4)]),
            _element(2, 2, [
              _note(2, 4, tie: TieEntity.start),
              _note(4, 4, tie: TieEntity.start),
            ]),
          ],
          [
            _element(4, 2, [
              _note(2, 4, tie: TieEntity.stop),
              _note(4, 4, tie: TieEntity.stop),
            ]),
            _element(6, 2, const []),
          ],
        ],
      ),
      ScoreStaffEntity(
        part: 'piano',
        name: 'Piano',
        abbreviation: 'Pno.',
        clef: ClefEntity.bass,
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
        clef: ClefEntity.percussion,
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
