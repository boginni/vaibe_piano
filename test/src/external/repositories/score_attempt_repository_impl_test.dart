import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/play_along_hands_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/scoring/score_attempt_entity.dart';
import 'package:vaibe_piano/src/domain/failures/score_attempts_failure.dart';
import 'package:vaibe_piano/src/external/datasources/score_attempts_datasource.dart';
import 'package:vaibe_piano/src/external/repositories/score_attempt_repository_impl.dart';

class _FakeScoreAttemptsDatasource implements ScoreAttemptsDatasource {
  Map<String, List<Map<String, dynamic>>> saved = {};
  bool broken = false;

  @override
  Future<Map<String, List<Map<String, dynamic>>>> read() async =>
      broken ? throw StateError('broken') : {...saved};

  @override
  Future<void> write(Map<String, List<Map<String, dynamic>>> attempts) async =>
      saved = attempts;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _FakeScoreAttemptsDatasource datasource;
  late ScoreAttemptRepositoryImpl repository;

  setUp(() {
    datasource = _FakeScoreAttemptsDatasource();
    repository = ScoreAttemptRepositoryImpl(datasource);
  });

  ScoreAttemptEntity attempt(int minute) => ScoreAttemptEntity(
    playedAt: DateTime(2026, 12, 12, 10, minute),
    score: 80 + minute,
    playedNotes: 10,
    missed: 2,
    wrong: 1,
    speed: 0.75,
    hands: PlayAlongHandsEnum.right,
    firstBar: 3,
    lastBar: 6,
    whole: false,
  );

  test('given two attempts saved '
      'when they are listed, and one deleted '
      'then they come latest first, apart from other songs', () async {
    await repository.save('/a.mxl', attempt(1));
    await repository.save('/a.mxl', attempt(2));
    await repository.save('/b.mxl', attempt(3));

    expect((await repository.list('/a.mxl')).success, [attempt(2), attempt(1)]);

    await repository.delete('/a.mxl', attempt(2));

    expect((await repository.list('/a.mxl')).success, [attempt(1)]);
    expect((await repository.list('/b.mxl')).success, [attempt(3)]);
    expect((await repository.list('/c.mxl')).success, isEmpty);
  });

  test('given scores that can not be read '
      'when one is saved '
      'then it fails, and nothing is written over them', () async {
    datasource.broken = true;

    final result = await repository.save('/a.mxl', attempt(1));

    expect(result.failure, isA<ScoreAttemptsFailure>());
    expect(datasource.saved, isEmpty);
  });
}
