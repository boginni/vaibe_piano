import 'level_instrument_enum.dart';
import 'level_tier_enum.dart';

class LevelEntity {
  const LevelEntity({
    required this.id,
    required this.number,
    required this.title,
    required this.composer,
    required this.tier,
    required this.tolerance,
    required this.file,
    this.instrument = LevelInstrumentEnum.piano,
  });

  // The scores that earn one, two and three stars.
  static const starScores = [50, 75, 95];

  final String id;
  final int number;
  final String title;
  final String composer;
  final LevelTierEnum tier;

  // How far from its time, in seconds, a note is still almost right.
  final double tolerance;

  final String file;

  final LevelInstrumentEnum instrument;

  // What the level's scores and fingering are kept under, as a song file's
  // are under its path.
  String get path => 'level:$id';

  static const _fileScheme = 'level-file:';

  // Where its song is read from to be heard without opening it.
  String get filePath => '$_fileScheme$file';

  // The level's file a path is for, null when it is any other file's.
  static String? fileOf(String path) =>
      path.startsWith(_fileScheme) ? path.substring(_fileScheme.length) : null;

  static int starsFor(int score) =>
      starScores.where((needed) => score >= needed).length;
}
