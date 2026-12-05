import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/dto/models/play_along_step_model.dart';

import '../../../fixtures/song_fixture.dart';

void main() {
  test(
    'given a grand staff with a tied chord and a drum part '
    'when its piano steps are made '
    'then each onset is one step of struck notes, ties and drums left out',
    () {
      final steps = PlayAlongStepModel.fromScore(
        songFixture().score,
        parts: {'piano', 'drums'},
      );

      expect([for (final step in steps) step.quarters], [0, 1, 2, 4]);
      expect(
        [for (final step in steps) step.notes],
        [
          {60, 48},
          {62},
          {64, 67},
          {43},
        ],
      );
    },
  );

  test(
    'given a part not chosen '
    'when steps are made '
    'then none come from it',
    () {
      expect(
        PlayAlongStepModel.fromScore(songFixture().score, parts: {}),
        isEmpty,
      );
    },
  );

  test(
    'given a grand staff '
    'when it turns into steps '
    'then each step keeps the notes of each hand apart',
    () {
      final steps = PlayAlongStepModel.fromScore(
        songFixture().score,
        parts: {'piano'},
      );

      expect(steps.first.right, {60});
      expect(steps.first.left, {48});
      expect(steps[2].right, {64, 67});
      expect(steps[2].left, isEmpty);
    },
  );
}
