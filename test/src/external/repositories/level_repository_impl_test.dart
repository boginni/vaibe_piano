import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/levels/level_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/levels/level_tier_enum.dart';
import 'package:vaibe_piano/src/external/datasources/levels_datasource.dart';
import 'package:vaibe_piano/src/external/datasources/score_attempts_datasource.dart';
import 'package:vaibe_piano/src/external/dto/models/play_along_step_model.dart';
import 'package:vaibe_piano/src/external/dto/models/song_formats/music_xml_song_format.dart';
import 'package:vaibe_piano/src/external/repositories/level_repository_impl.dart';

class _FakeScoreAttemptsDatasource implements ScoreAttemptsDatasource {
  Map<String, List<Map<String, dynamic>>> saved = {};

  @override
  Future<Map<String, List<Map<String, dynamic>>>> read() async => saved;

  @override
  Future<void> write(Map<String, List<Map<String, dynamic>>> attempts) async =>
      saved = attempts;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final datasource = LevelsDatasource(rootBundle);
  late _FakeScoreAttemptsDatasource attempts;
  late LevelRepositoryImpl repository;

  setUp(() {
    attempts = _FakeScoreAttemptsDatasource();
    repository = LevelRepositoryImpl(datasource, attempts);
  });

  Map<String, dynamic> attempt(int score) => {
    'played_at': '2026-12-12T10:00:00.000',
    'score': score,
    'in_time': 1,
    'missed': 0,
    'wrong': 0,
    'speed': 1,
    'hands': 'both',
    'first_bar': 1,
    'last_bar': 8,
    'whole': true,
  };

  test(
    'given the app installed '
    'when the levels are listed '
    'then there are 52, from beginner to professional, none played',
    () async {
      final levels = (await repository.list()).success;

      expect(levels.length, 52);
      expect(
        [for (final l in levels) l.level.number],
        [
          for (var i = 1; i <= 52; i++) i,
        ],
      );
      expect({for (final l in levels) l.level.id}.length, 52);
      final tiers = [for (final l in levels) l.level.tier.index];
      expect(tiers, [...tiers]..sort());
      expect(tiers.toSet().length, LevelTierEnum.values.length);
      expect(levels.every((l) => l.best == null && l.stars == 0), isTrue);
    },
  );

  test('given attempts saved at a level '
      'when the levels are listed '
      'then it has the stars of the best one', () async {
    attempts.saved = {
      'level:hot_cross_buns': [attempt(60), attempt(80), attempt(40)],
    };

    final level = (await repository.list()).success.first;

    expect(level.best, 80);
    expect(level.attempts, 3);
    expect(level.stars, 2);
  });

  test('given every level '
      'when its song is read '
      'then it has notes to play on a piano', () async {
    for (final progress in (await repository.list()).success) {
      final LevelEntity level = progress.level;
      final song = const MusicXmlSongFormat().read(
        await datasource.readFile(level.file),
        fileName: level.file,
      );
      final steps = PlayAlongStepModel.fromScore(
        song.score,
        parts: {for (final i in song.instruments) i.part},
      );

      expect(steps.length, greaterThan(15), reason: level.id);
      expect(
        steps.expand((s) => s.notes).every((n) => n >= 21 && n <= 108),
        isTrue,
        reason: level.id,
      );
      expect(song.timing.bpm, inInclusiveRange(30, 200), reason: level.id);
    }
  });
}
