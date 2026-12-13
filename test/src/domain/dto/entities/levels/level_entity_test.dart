import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/levels/level_entity.dart';

void main() {
  test('given the scores 50, 75 and 95 '
      'when stars are given '
      'then each one reached is a star', () {
    expect([0, 49, 50, 74, 75, 94, 95].map(LevelEntity.starsFor), [
      0,
      0,
      1,
      1,
      2,
      2,
      3,
    ]);
  });
}
