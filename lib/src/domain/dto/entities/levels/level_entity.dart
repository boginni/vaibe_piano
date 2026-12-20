import 'level_instrument_enum.dart';
import 'level_tier_enum.dart';

class LevelEntity {
  const LevelEntity({
    required this.id,
    required this.number,
    required this.title,
    required this.composer,
    required this.tier,
    required this.file,
    this.instrument = LevelInstrumentEnum.piano,
  });

  static const starScores = [50, 75, 95];

  final String id;
  final int number;
  final String title;
  final String composer;
  final LevelTierEnum tier;

  final String file;

  final LevelInstrumentEnum instrument;

  String get path => 'level:$id';

  static const _fileScheme = 'level-file:';

  String get filePath => '$_fileScheme$file';

  static String? fileOf(String path) =>
      path.startsWith(_fileScheme) ? path.substring(_fileScheme.length) : null;

  static int starsFor(int score) =>
      starScores.where((neededScore) => score >= neededScore).length;
}
