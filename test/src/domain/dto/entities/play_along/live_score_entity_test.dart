import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/live_score_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/precision_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/records/note_start_record.dart';

void main() {
  test('given a tolerance '
      'when notes come early or late '
      'then they are worth 100% in time, 80% within it and 40% later', () {
    const precision = PrecisionEntity(toleranceSeconds: 0.1);

    expect([0.0, 0.03, -0.03].map(precision.credit), everyElement(1));
    expect([0.04, 0.1, -0.1].map(precision.credit), everyElement(0.8));
    expect([0.11, 2.0].map(precision.credit), everyElement(0.4));
  });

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
      'then it gets 75', () {
    var run = const LiveScoreEntity(totalNotes: 10);
    for (final credit in [1, 1, 1, 1, 1, 1, 1, 0.8, 0.4]) {
      run = run.hit(credit.toDouble());
    }

    expect(
      run
          .miss({const NoteStartRecord(start: 9, note: 60)})
          .mistake()
          .letGo(1)
          .score,
      75,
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

  test('given two notes in time '
      'when one is let go at once, then both '
      'then 15% and 30% are taken off', () {
    final run = const LiveScoreEntity(totalNotes: 2).hit(1).hit(1);

    expect(run.letGo(1).score, 85);
    expect(run.letGo(1).letGo(1).score, 70);
    expect(run.letGo(0.5).letGoEarly, 1);
    expect(const LiveScoreEntity(totalNotes: 1).hit(0).letGo(1).score, 0);
  });
}
