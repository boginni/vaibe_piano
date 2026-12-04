import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along_step_entity.dart';
import 'package:vaibe_piano/src/external/repositories/play_along_repository_impl.dart';

import '../../fixtures/song_fixture.dart';

void main() {
  late PlayAlongRepositoryImpl repository;
  late List<double?> reached;

  void start({double from = 0}) => repository.start(
    songFixture(),
    parts: {'piano'},
    from: from,
    onStep: (PlayAlongStepEntity? step) => reached.add(step?.quarters),
  );

  setUp(() {
    repository = PlayAlongRepositoryImpl();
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
}
