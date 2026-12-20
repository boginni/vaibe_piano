import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/external/stores/play_along_progress_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/let_go_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/note_hold_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_hands_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_step_entity.dart';
import 'package:vaibe_piano/src/external/repositories/play_along_repository_impl.dart';

import '../../fixtures/song_fixture.dart';

import 'package:vaibe_piano/src/domain/dto/entities/play_along/records/note_start_record.dart';

void main() {
  Matcher hold(LetGoEnum letGo, double heldShare) => isA<NoteHoldEntity>()
      .having((hold) => hold.letGo, 'letGo', letGo)
      .having((hold) => hold.heldShare, 'heldShare', closeTo(heldShare, 1e-9));

  final inTime = hold(LetGoEnum.inTime, 1);
  final late = hold(LetGoEnum.late, 1);
  Matcher early(double heldShare) => hold(LetGoEnum.early, heldShare);

  late PlayAlongRepositoryImpl repository;
  late List<double?> reached;

  void start({
    double from = 0,
    double? until,
    PlayAlongHandsEnum hands = PlayAlongHandsEnum.both,
  }) => repository.start(
    songFixture(),
    parts: {'piano'},
    hands: hands,
    fromQuarters: from,
    untilQuarters: until,
    onStep: (PlayAlongStepEntity? step) => reached.add(step?.quarters),
  );

  setUp(() {
    repository = PlayAlongRepositoryImpl(store: PlayAlongProgressStore());
    reached = [];
  });

  test(
    'given a play-along started '
    'when nothing is played '
    'then it waits on the first step',
    () {
      start();

      expect(reached, [0.0]);
    },
  );

  test(
    'given a chord to play '
    'when only some of its notes are struck '
    'then it keeps waiting until the last one',
    () {
      start();

      repository.notePlayed(60);
      expect(reached, [0.0]);

      repository.notePlayed(48);
      expect(reached, [0.0, 1.0]);
    },
  );

  test(
    'given a step to play '
    'when wrong notes are struck '
    'then they are let go and it keeps waiting',
    () {
      start(from: 1);

      repository
        ..notePlayed(61)
        ..notePlayed(63);

      expect(reached, [1.0]);
    },
  );

  test(
    'given the last step '
    'when it is played '
    'then the song is played through',
    () {
      start(from: 3);

      repository.notePlayed(43);
      repository.notePlayed(43);

      expect(reached, [4.0, null]);
    },
  );

  test(
    'given a play-along stopped '
    'when notes are struck '
    'then nothing is reported',
    () {
      start();
      repository
        ..stop()
        ..notePlayed(60)
        ..notePlayed(48);

      expect(reached, [0.0]);
    },
  );

  test(
    'given either hand will do '
    'when one hand plays its notes of a step for both hands '
    'then it goes on',
    () {
      start(hands: PlayAlongHandsEnum.either);

      repository.notePlayed(48);

      expect(reached, [0.0, 1.0]);
    },
  );

  test(
    'given either hand will do '
    'when notes of both hands are struck but neither hand is complete '
    'then it keeps waiting',
    () {
      start(hands: PlayAlongHandsEnum.either, from: 2);

      repository.notePlayed(64);

      expect(reached, [2.0]);
    },
  );

  test(
    'given the right hand alone '
    'when its notes are played '
    'then it never waits on the left hand',
    () {
      start(hands: PlayAlongHandsEnum.right);
      for (final note in [60, 62, 64, 67]) {
        repository.notePlayed(note);
      }

      expect(reached, [0.0, 1.0, 2.0, null]);
    },
  );

  test(
    'given the left hand alone '
    'when its notes are played '
    'then it skips the steps only the right hand plays',
    () {
      start(hands: PlayAlongHandsEnum.left);
      repository
        ..notePlayed(60)
        ..notePlayed(48)
        ..notePlayed(43);

      expect(reached, [0.0, 4.0, null]);
    },
  );

  test(
    'given a loop over the first two beats '
    'when its steps are played '
    'then it is done before the steps past its end',
    () {
      start(until: 2);
      repository
        ..notePlayed(60)
        ..notePlayed(48)
        ..notePlayed(62);

      expect(reached, [0.0, 1.0, null]);
    },
  );

  test('given A4, B4, A4, A4, C4 to play '
      'when A4, B4 and A4 are struck once each '
      'then it waits on the second A4, not past it', () {
    ScoreElementEntity note(double start, int step) => ScoreElementEntity(
      start: start,
      offset: start % 4,
      duration: 1,
      type: 'quarter',
      dots: 0,
      rest: false,
      notes: [
        ScoreNoteEntity(
          step: step,
          octave: 4,
          alter: 0,
          accidental: '',
          tie: TieEnum.none,
        ),
      ],
    );
    repository.start(
      SongEntity(
        title: 'Repeated',
        timing: const TimingEntity(
          bpm: 120,
          beatsPerBar: 4,
          lead: 0,
          steady: true,
        ),
        score: ScoreEntity(
          sharps: 0,
          beatsPerBar: 4,
          bars: 2,
          groups: const [],
          staves: [
            ScoreStaffEntity(
              part: 'piano',
              name: 'Piano',
              abbreviation: 'Pno.',
              clef: ClefEnum.treble,
              measures: [
                [note(0, 5), note(1, 6), note(2, 5), note(3, 5)],
                [note(4, 0)],
              ],
            ),
          ],
        ),
      ),
      parts: {'piano'},
      hands: PlayAlongHandsEnum.both,
      fromQuarters: 0,
      onStep: (step) => reached.add(step?.quarters),
    );

    repository
      ..notePlayed(69)
      ..notePlayed(71)
      ..notePlayed(69);

    expect(reached, [0.0, 1.0, 2.0, 3.0]);
  });

  test(
    'given a live practice from the start '
    'when C4 is struck in time, again, and D4 early, then time goes by '
    'then only the first counts, and the notes gone by unplayed are missed',
    () {
      final first = repository.startLive(
        songFixture(),
        parts: {'piano'},
        hands: PlayAlongHandsEnum.both,
        fromQuarters: 0,
      );
      expect(first?.quarters, 0);

      expect(
        repository.strike(60, quarters: 0.1, window: 0.4),
        closeTo(0.1, 1e-9),
      );
      expect(repository.strike(60, quarters: 0.1, window: 0.4), isNull);
      expect(repository.strike(62, quarters: 0.1, window: 0.4), isNull);

      expect(repository.pass(1.5, window: 0.4), isEmpty);
      expect(repository.upcoming()?.quarters, 2);
      expect(repository.pass(2.3, window: 0.4), [
        const NoteStartRecord(start: 1, note: 62),
      ]);
      expect(
        repository.pass(4.1, window: 0.4),
        contains(const NoteStartRecord(start: 0, note: 48)),
      );
    },
  );

  test('given a live practice '
      'when it starts from the first note, later, or with one hand '
      'then only the notes it has to play are counted', () {
    int countFrom(double from, PlayAlongHandsEnum hands) {
      repository.startLive(
        songFixture(),
        parts: {'piano'},
        hands: hands,
        fromQuarters: from,
      );

      return repository.countLiveNotes();
    }

    expect(countFrom(0, PlayAlongHandsEnum.both), 6);
    expect(countFrom(1, PlayAlongHandsEnum.both), 4);
    expect(countFrom(0, PlayAlongHandsEnum.left), 2);

    repository.strike(48, quarters: 0, window: 0.2);
    expect(repository.countLiveNotes(), 2);
  });

  test(
    'given a live practice with C3 written for four beats '
    'when it is struck late, while it lasts, then again '
    'then it counts as that note once, and the song has gone on meanwhile',
    () {
      repository.startLive(
        songFixture(),
        parts: {'piano'},
        hands: PlayAlongHandsEnum.both,
        fromQuarters: 0,
      );
      repository.pass(1.5, window: 0.2);
      expect(repository.upcoming()?.quarters, 2);

      expect(repository.strike(48, quarters: 1.5, window: 0.2), 1.5);
      expect(repository.strike(48, quarters: 1.6, window: 0.2), isNull);
      expect(
        repository.pass(4.5, window: 0.2),
        isNot(contains(const NoteStartRecord(start: 0, note: 48))),
      );
    },
  );

  group('given A4 written twice in a row, a beat each', () {
    late PlayAlongRepositoryImpl repository;

    setUp(() {
      ScoreElementEntity note(double start) => ScoreElementEntity(
        start: start,
        offset: start % 4,
        duration: 1,
        type: 'quarter',
        dots: 0,
        rest: false,
        notes: const [
          ScoreNoteEntity(
            step: 5,
            octave: 4,
            alter: 0,
            accidental: '',
            tie: TieEnum.none,
          ),
        ],
      );
      repository = PlayAlongRepositoryImpl(store: PlayAlongProgressStore())
        ..startLive(
          SongEntity(
            title: 'Repeated',
            timing: const TimingEntity(
              bpm: 60,
              beatsPerBar: 4,
              lead: 0,
              steady: true,
            ),
            score: ScoreEntity(
              sharps: 0,
              beatsPerBar: 4,
              bars: 1,
              groups: const [],
              staves: [
                ScoreStaffEntity(
                  part: 'piano',
                  name: 'Piano',
                  abbreviation: 'Pno.',
                  clef: ClefEnum.treble,
                  measures: [
                    [note(0), note(1)],
                  ],
                ),
              ],
            ),
          ),
          parts: {'piano'},
          hands: PlayAlongHandsEnum.both,
          fromQuarters: 0,
        );
    });

    test('when it is struck just before the second '
        'then it is the second, and the first can no longer be played', () {
      expect(
        repository.strike(69, quarters: 0.9, window: 0.2),
        closeTo(-0.1, 1e-9),
      );
      expect(repository.pass(1.3, window: 0.2), [
        const NoteStartRecord(start: 0, note: 69),
      ]);
    });

    test('when each is held for half of it '
        'then both were held enough and let go in time', () {
      repository.strike(69, quarters: 0, window: 0.2);
      expect(repository.release(69, quarters: 0.5, window: 0.2), [inTime]);

      repository.strike(69, quarters: 1, window: 0.2);
      expect(repository.release(69, quarters: 1.5, window: 0.2), [inTime]);
    });

    test('when the pedal holds the first until the second is struck '
        'then the first is in time', () {
      repository
        ..strike(69, quarters: 0, window: 0.2)
        ..pedal(isPressed: true, quarters: 0, window: 0.2)
        ..release(69, quarters: 0.1, window: 0.2)
        ..strike(69, quarters: 1, window: 0.2);

      expect(repository.heldPastEnd(1, window: 0.2), [inTime]);
      expect(repository.heldPastEnd(1, window: 0.2), isEmpty);
    });

    test('when the first is let go before half of it '
        'then it was held for its share until then', () {
      repository.strike(69, quarters: 0, window: 0.2);

      expect(repository.release(69, quarters: 0.375, window: 0.2), [
        early(0.75),
      ]);
    });

    test('when it is struck later than the second lasts '
        'then it is neither', () {
      expect(repository.strike(69, quarters: 2.3, window: 0.2), isNull);
    });

    test('when the note is shorter than its window '
        'then it still counts after its end', () {
      expect(
        repository.strike(69, quarters: 2.3, window: 1.5),
        closeTo(1.3, 1e-9),
      );
    });
  });

  group('given C3 struck in time, written for four beats', () {
    late PlayAlongRepositoryImpl repository;

    setUp(() {
      repository = PlayAlongRepositoryImpl(store: PlayAlongProgressStore())
        ..startLive(
          songFixture(),
          parts: {'piano'},
          hands: PlayAlongHandsEnum.both,
          fromQuarters: 0,
        )
        ..strike(48, quarters: 0, window: 0.2);
    });

    test('when it is let go an eighth before its end '
        'then it is in time', () {
      expect(repository.release(48, quarters: 3.5, window: 0.2), [inTime]);
    });

    test('when it is let go within a window wider than an eighth '
        'then it is in time', () {
      expect(repository.release(48, quarters: 3.3, window: 0.7), [inTime]);
    });

    test('when it is let go earlier '
        'then it was held for its share until then, counted once', () {
      expect(repository.release(48, quarters: 1.75, window: 0.2), [early(0.5)]);
      expect(repository.release(48, quarters: 1.75, window: 0.2), isEmpty);
    });

    test('when it is let go an eighth after its end '
        'then it is in time', () {
      expect(repository.heldPastEnd(4.5, window: 0.2), isEmpty);
      expect(repository.release(48, quarters: 4.5, window: 0.2), [inTime]);
    });

    test('when it is still held later than that '
        'then it is late, counted once', () {
      expect(repository.heldPastEnd(4.6, window: 0.2), [late]);
      expect(repository.heldPastEnd(4.7, window: 0.2), isEmpty);
      expect(repository.release(48, quarters: 4.8, window: 0.2), isEmpty);
    });

    test('when the pedal, or the end of the run, comes before that '
        'then it is in time', () {
      expect(
        repository.heldPastEnd(double.infinity, window: 0.2),
        [inTime],
      );

      repository
        ..startLive(
          songFixture(),
          parts: {'piano'},
          hands: PlayAlongHandsEnum.both,
          fromQuarters: 0,
        )
        ..strike(48, quarters: 0, window: 0.2)
        ..pedal(isPressed: true, quarters: 1, window: 0.2);
      expect(repository.heldPastEnd(4.6, window: 0.2), [inTime]);
    });

    test('when its key is let go with the pedal down '
        'then it goes on until the pedal comes up', () {
      repository.pedal(isPressed: true, quarters: 0, window: 0.2);

      expect(repository.release(48, quarters: 0.1, window: 0.2), isEmpty);
      expect(repository.pedal(isPressed: false, quarters: 1.75, window: 0.2), [
        early(0.5),
      ]);
    });

    test('when a note it has none of is let go '
        'then nothing is said of it', () {
      expect(repository.release(61, quarters: 0, window: 0.2), isEmpty);
    });
  });

  group('given pitches heard together, strongest first', () {
    final repository = PlayAlongRepositoryImpl(store: PlayAlongProgressStore());

    test('when a note is expected '
        'then the primary is the one nearest it, even if weaker', () {
      expect(
        repository.primaryPitch(
          [81, 61.2],
          expectedNotes: {60},
          recentPitch: null,
        ),
        1,
      );
    });

    test('when nothing is expected '
        'then the primary is the one nearest what was played lately', () {
      expect(
        repository.primaryPitch(
          [81, 62.1],
          expectedNotes: const {},
          recentPitch: 62,
        ),
        1,
      );
    });

    test('when nothing is expected nor was played '
        'then the primary is the strongest', () {
      expect(
        repository.primaryPitch(
          [81, 62],
          expectedNotes: const {},
          recentPitch: null,
        ),
        0,
      );
    });

    test('when two are as near '
        'then the primary is the stronger', () {
      expect(
        repository.primaryPitch(
          [61, 59],
          expectedNotes: {60},
          recentPitch: null,
        ),
        0,
      );
    });
  });
}
