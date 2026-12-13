import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_hands_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/scoring/score_attempt_entity.dart';

void main() {
  ScoreAttemptEntity attempt(
    int score, {
    double speed = 1,
    bool whole = true,
    PlayAlongHandsEnum hands = PlayAlongHandsEnum.both,
  }) => ScoreAttemptEntity(
    playedAt: DateTime(2026),
    score: score,
    playedNotes: score,
    missed: 0,
    wrong: 0,
    speed: speed,
    hands: hands,
    firstBar: 1,
    lastBar: 4,
    whole: whole,
  );

  test('given runs of the whole song '
      'when one does better than all of them '
      'then it is the best, and not when it only does as well', () {
    final others = [attempt(60), attempt(80)];
    expect(attempt(81).isBestOf(others), isTrue);
    expect(attempt(80).isBestOf(others), isFalse);
    expect(attempt(1).isBestOf(const []), isTrue);
    expect(attempt(0).isBestOf(const []), isFalse);
  });

  test('given a better run that was slower, partial or with one hand '
      'when the song is played whole, at speed and with both '
      'then that is still the best of its kind', () {
    expect(
      attempt(70).isBestOf([
        attempt(100, speed: 0.5),
        attempt(100, whole: false),
        attempt(100, hands: PlayAlongHandsEnum.right),
      ]),
      isTrue,
    );
    expect(attempt(100, whole: false).isBestOf(const []), isFalse);
  });
}
