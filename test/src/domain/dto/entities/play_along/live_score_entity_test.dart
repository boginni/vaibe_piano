import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/live_score_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/precision_entity.dart';

void main() {
  test('given a tolerance '
      'when notes come early or late '
      'then they count in full within it, then less until the window', () {
    const precision = PrecisionEntity(tolerance: 0.1);

    expect(precision.window, closeTo(0.2, 1e-9));
    expect(precision.credit(0), 1);
    expect(precision.credit(-0.1), 1);
    expect(precision.credit(0.15), closeTo(0.5, 1e-9));
    expect(precision.credit(-0.2), closeTo(0, 1e-9));
    expect(precision.credit(0.3), 0);
  });

  test('given a live run '
      'when notes are hit, missed and wrong '
      'then the score goes from 0 to 100 over the notes gone by', () {
    const start = LiveScoreEntity();
    expect(start.score, 0);

    final perfect = start.hit(1).hit(1);
    expect(perfect.score, 100);
    expect(perfect.hit(0.5).hit(0.5).score, 75);
    expect(perfect.miss({(1, 60), (1, 64)}).score, 50);
    expect(perfect.mistake().mistake().score, 67);
    expect(start.miss({(1, 60)}).mistake().score, 0);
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
    final run = const LiveScoreEntity().hit(1).hit(1);

    expect(run.letGo(1).score, 85);
    expect(run.letGo(1).letGo(1).score, 70);
    expect(run.letGo(0.5).letGoEarly, 1);
    expect(const LiveScoreEntity().hit(0).letGo(1).score, 0);
  });
}
