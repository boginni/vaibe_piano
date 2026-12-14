import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/let_go_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/live_score_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/note_hold_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/precision_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/records/note_start_record.dart';

void main() {
  test(
    'given the margins of every song and level '
    'when notes come early or late '
    'then a press is worth half a note in time, 40% almost and 20% later',
    () {
      const precision = PrecisionEntity();

      expect([0.0, 0.03, -0.03].map(precision.credit), everyElement(0.5));
      expect([0.04, 0.125, -0.125].map(precision.credit), everyElement(0.4));
      expect([0.13, 2.0].map(precision.credit), everyElement(0.2));
    },
  );

  test('given a live run '
      'when notes are hit, missed and wrong '
      'then the score is their share of the whole run', () {
    const start = LiveScoreEntity(totalNotes: 4);
    expect(start.score, 0);

    final perfect = start.hit(1).hit(1);
    expect(const LiveScoreEntity().score, 0);
    expect(start.hit(1).score, 25);
    expect(perfect.score, 50);
    expect(perfect.hit(1).hit(1).score, 100);
    expect(perfect.hit(0.5).hit(0.5).score, 75);
    expect(
      perfect.miss({
        const NoteStartRecord(start: 1, note: 60),
        const NoteStartRecord(start: 1, note: 64),
      }).score,
      50,
    );
    expect(perfect.mistake().mistake().score, 40);
    expect(
      start.miss({const NoteStartRecord(start: 1, note: 60)}).mistake().score,
      0,
    );
  });

  test('given the example of docs/scoring.md '
      'when it is scored '
      'then it gets 77', () {
    var run = const LiveScoreEntity(totalNotes: 10);
    for (final credit in [0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.4, 0.2]) {
      run = run.hit(credit).held(const NoteHoldEntity());
    }

    expect(
      run
          .miss({const NoteStartRecord(start: 9, note: 60)})
          .mistake()
          .hit(0.5)
          .held(
            const NoteHoldEntity(heldShare: 0, letGo: LetGoEnum.early),
          )
          .score,
      77,
    );
  });

  test('given the speed changed '
      'when the run has started, or not yet '
      'then the slowest counts, or the latest', () {
    const start = LiveScoreEntity(speed: 0.5);

    expect(start.at(1).speed, 1);
    expect(start.hit(1).at(1).speed, 0.5);
    expect(start.hit(1).at(0.25).speed, 0.25);
  });

  test('given a note pressed in time '
      'when it is let go in time, too late, halfway or at once '
      'then holding adds up to 25 points, and letting go in time 25', () {
    final run = const LiveScoreEntity(totalNotes: 1).hit(0.5);

    int scoreOf(double heldShare, LetGoEnum letGo) =>
        run.held(NoteHoldEntity(heldShare: heldShare, letGo: letGo)).score;

    expect(run.score, 50);
    expect(scoreOf(1, LetGoEnum.inTime), 100);
    expect(scoreOf(1, LetGoEnum.late), 75);
    expect(scoreOf(0.4, LetGoEnum.early), 60);
    expect(scoreOf(0, LetGoEnum.early), 50);
  });
}
