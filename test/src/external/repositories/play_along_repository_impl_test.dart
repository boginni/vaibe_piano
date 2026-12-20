import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/external/stores/play_along_progress_store.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/song_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/let_go_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/note_hold_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_hands_enum.dart';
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

  Future<void> start({
    double from = 0,
    double? until,
    PlayAlongHandsEnum hands = PlayAlongHandsEnum.both,
  }) async {
    final startResult = await repository.start(
      songFixture(),
      parts: {'piano'},
      hands: hands,
      fromQuarters: from,
      untilQuarters: until,
    );

    reached.add(startResult.success?.quarters);
  }

  Future<void> play(int note) async {
    final playedResult = await repository.notePlayed(note);

    if (playedResult.success) {
      reached.add((await repository.waitedStep()).success?.quarters);
    }
  }

  setUp(() {
    repository = PlayAlongRepositoryImpl(store: PlayAlongProgressStore());
    reached = [];
  });

  test(
    'given a play-along started '
    'when nothing is played '
    'then it waits on the first step',
    () async {
      await start();

      expect(reached, [0.0]);
    },
  );

  test(
    'given a chord to play '
    'when only some of its notes are struck '
    'then it keeps waiting until the last one',
    () async {
      await start();

      await play(60);
      expect(reached, [0.0]);

      await play(48);
      expect(reached, [0.0, 1.0]);
    },
  );

  test(
    'given a step to play '
    'when wrong notes are struck '
    'then they are let go and it keeps waiting',
    () async {
      await start(from: 1);

      await play(61);

      await play(63);

      expect(reached, [1.0]);
    },
  );

  test(
    'given the last step '
    'when it is played '
    'then the song is played through',
    () async {
      await start(from: 3);

      await play(43);
      await play(43);

      expect(reached, [4.0, null]);
    },
  );

  test(
    'given a play-along stopped '
    'when notes are struck '
    'then nothing is reported',
    () async {
      await start();
      await repository.stop();
      await play(60);
      await play(48);

      expect(reached, [0.0]);
    },
  );

  test(
    'given either hand will do '
    'when one hand plays its notes of a step for both hands '
    'then it goes on',
    () async {
      await start(hands: PlayAlongHandsEnum.either);

      await play(48);

      expect(reached, [0.0, 1.0]);
    },
  );

  test(
    'given either hand will do '
    'when notes of both hands are struck but neither hand is complete '
    'then it keeps waiting',
    () async {
      await start(hands: PlayAlongHandsEnum.either, from: 2);

      await play(64);

      expect(reached, [2.0]);
    },
  );

  test(
    'given the right hand alone '
    'when its notes are played '
    'then it never waits on the left hand',
    () async {
      await start(hands: PlayAlongHandsEnum.right);
      for (final note in [60, 62, 64, 67]) {
        await play(note);
      }

      expect(reached, [0.0, 1.0, 2.0, null]);
    },
  );

  test(
    'given the left hand alone '
    'when its notes are played '
    'then it skips the steps only the right hand plays',
    () async {
      await start(hands: PlayAlongHandsEnum.left);
      await play(60);
      await play(48);
      await play(43);

      expect(reached, [0.0, 4.0, null]);
    },
  );

  test(
    'given a loop over the first two beats '
    'when its steps are played '
    'then it is done before the steps past its end',
    () async {
      await start(until: 2);
      await play(60);
      await play(48);
      await play(62);

      expect(reached, [0.0, 1.0, null]);
    },
  );

  test('given A4, B4, A4, A4, C4 to play '
      'when A4, B4 and A4 are struck once each '
      'then it waits on the second A4, not past it', () async {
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
    final startResult = await repository.start(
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
    );

    reached.add(startResult.success?.quarters);
    await play(69);
    await play(71);
    await play(69);

    expect(reached, [0.0, 1.0, 2.0, 3.0]);
  });

  test(
    'given a live practice from the start '
    'when C4 is struck in time, again, and D4 early, then time goes by '
    'then only the first counts, and the notes gone by unplayed are missed',
    () async {
      final first = (await repository.startLive(
        songFixture(),
        parts: {'piano'},
        hands: PlayAlongHandsEnum.both,
        fromQuarters: 0,
      )).success;
      expect(first?.quarters, 0);

      expect(
        (await repository.strike(60, quarters: 0.1, window: 0.4)).success,
        closeTo(0.1, 1e-9),
      );
      expect(
        (await repository.strike(60, quarters: 0.1, window: 0.4)).success,
        isNull,
      );
      expect(
        (await repository.strike(62, quarters: 0.1, window: 0.4)).success,
        isNull,
      );

      expect((await repository.pass(1.5, window: 0.4)).success, isEmpty);
      expect((await repository.upcoming()).success?.quarters, 2);
      expect((await repository.pass(2.3, window: 0.4)).success, [
        const NoteStartRecord(start: 1, note: 62),
      ]);
      expect(
        (await repository.pass(4.1, window: 0.4)).success,
        contains(const NoteStartRecord(start: 0, note: 48)),
      );
    },
  );

  test('given a live practice '
      'when it starts from the first note, later, or with one hand '
      'then only the notes it has to play are counted', () async {
    Future<int> countFrom(double from, PlayAlongHandsEnum hands) async {
      await repository.startLive(
        songFixture(),
        parts: {'piano'},
        hands: hands,
        fromQuarters: from,
      );

      return (await repository.countLiveNotes()).success;
    }

    expect(await countFrom(0, PlayAlongHandsEnum.both), 6);
    expect(await countFrom(1, PlayAlongHandsEnum.both), 4);
    expect(await countFrom(0, PlayAlongHandsEnum.left), 2);

    await repository.strike(48, quarters: 0, window: 0.2);
    expect((await repository.countLiveNotes()).success, 2);
  });

  test(
    'given a live practice with C3 written for four beats '
    'when it is struck late, while it lasts, then again '
    'then it counts as that note once, and the song has gone on meanwhile',
    () async {
      await repository.startLive(
        songFixture(),
        parts: {'piano'},
        hands: PlayAlongHandsEnum.both,
        fromQuarters: 0,
      );
      await repository.pass(1.5, window: 0.2);
      expect((await repository.upcoming()).success?.quarters, 2);

      expect(
        (await repository.strike(48, quarters: 1.5, window: 0.2)).success,
        1.5,
      );
      expect(
        (await repository.strike(48, quarters: 1.6, window: 0.2)).success,
        isNull,
      );
      expect(
        (await repository.pass(4.5, window: 0.2)).success,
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

    test(
      'when it is struck just before the second '
      'then it is the second, and the first can no longer be played',
      () async {
        expect(
          (await repository.strike(69, quarters: 0.9, window: 0.2)).success,
          closeTo(-0.1, 1e-9),
        );
        expect((await repository.pass(1.3, window: 0.2)).success, [
          const NoteStartRecord(start: 0, note: 69),
        ]);
      },
    );

    test('when each is held for half of it '
        'then both were held enough and let go in time', () async {
      await repository.strike(69, quarters: 0, window: 0.2);
      expect(
        (await repository.release(69, quarters: 0.5, window: 0.2)).success,
        [inTime],
      );

      await repository.strike(69, quarters: 1, window: 0.2);
      expect(
        (await repository.release(69, quarters: 1.5, window: 0.2)).success,
        [inTime],
      );
    });

    test('when the pedal holds the first until the second is struck '
        'then the first is in time', () async {
      await repository.strike(69, quarters: 0, window: 0.2);
      await repository.pedal(isPressed: true, quarters: 0, window: 0.2);
      await repository.release(69, quarters: 0.1, window: 0.2);
      await repository.strike(69, quarters: 1, window: 0.2);

      expect((await repository.heldPastEnd(1, window: 0.2)).success, [inTime]);
      expect((await repository.heldPastEnd(1, window: 0.2)).success, isEmpty);
    });

    test('when the first is let go before half of it '
        'then it was held for its share until then', () async {
      await repository.strike(69, quarters: 0, window: 0.2);

      expect(
        (await repository.release(69, quarters: 0.375, window: 0.2)).success,
        [
          early(0.75),
        ],
      );
    });

    test('when it is struck later than the second lasts '
        'then it is neither', () async {
      expect(
        (await repository.strike(69, quarters: 2.3, window: 0.2)).success,
        isNull,
      );
    });

    test('when the note is shorter than its window '
        'then it still counts after its end', () async {
      expect(
        (await repository.strike(69, quarters: 2.3, window: 1.5)).success,
        closeTo(1.3, 1e-9),
      );
    });
  });

  group('given C3 struck in time, written for four beats', () {
    late PlayAlongRepositoryImpl repository;

    setUp(() async {
      repository = PlayAlongRepositoryImpl(store: PlayAlongProgressStore());
      await repository.startLive(
        songFixture(),
        parts: {'piano'},
        hands: PlayAlongHandsEnum.both,
        fromQuarters: 0,
      );
      await repository.strike(48, quarters: 0, window: 0.2);
    });

    test('when it is let go an eighth before its end '
        'then it is in time', () async {
      expect(
        (await repository.release(48, quarters: 3.5, window: 0.2)).success,
        [inTime],
      );
    });

    test('when it is let go within a window wider than an eighth '
        'then it is in time', () async {
      expect(
        (await repository.release(48, quarters: 3.3, window: 0.7)).success,
        [inTime],
      );
    });

    test('when it is let go earlier '
        'then it was held for its share until then, counted once', () async {
      expect(
        (await repository.release(48, quarters: 1.75, window: 0.2)).success,
        [early(0.5)],
      );
      expect(
        (await repository.release(48, quarters: 1.75, window: 0.2)).success,
        isEmpty,
      );
    });

    test('when it is let go an eighth after its end '
        'then it is in time', () async {
      expect((await repository.heldPastEnd(4.5, window: 0.2)).success, isEmpty);
      expect(
        (await repository.release(48, quarters: 4.5, window: 0.2)).success,
        [inTime],
      );
    });

    test('when it is still held later than that '
        'then it is late, counted once', () async {
      expect((await repository.heldPastEnd(4.6, window: 0.2)).success, [late]);
      expect((await repository.heldPastEnd(4.7, window: 0.2)).success, isEmpty);
      expect(
        (await repository.release(48, quarters: 4.8, window: 0.2)).success,
        isEmpty,
      );
    });

    test('when the pedal, or the end of the run, comes before that '
        'then it is in time', () async {
      expect(
        (await repository.heldPastEnd(double.infinity, window: 0.2)).success,
        [inTime],
      );

      await repository.startLive(
        songFixture(),
        parts: {'piano'},
        hands: PlayAlongHandsEnum.both,
        fromQuarters: 0,
      );

      await repository.strike(48, quarters: 0, window: 0.2);

      await repository.pedal(isPressed: true, quarters: 1, window: 0.2);
      expect((await repository.heldPastEnd(4.6, window: 0.2)).success, [
        inTime,
      ]);
    });

    test('when its key is let go with the pedal down '
        'then it goes on until the pedal comes up', () async {
      await repository.pedal(isPressed: true, quarters: 0, window: 0.2);

      expect(
        (await repository.release(48, quarters: 0.1, window: 0.2)).success,
        isEmpty,
      );
      expect(
        (await repository.pedal(
          isPressed: false,
          quarters: 1.75,
          window: 0.2,
        )).success,
        [
          early(0.5),
        ],
      );
    });

    test('when a note it has none of is let go '
        'then nothing is said of it', () async {
      expect(
        (await repository.release(61, quarters: 0, window: 0.2)).success,
        isEmpty,
      );
    });
  });
}
