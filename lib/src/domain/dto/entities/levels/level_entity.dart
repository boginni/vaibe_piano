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
  });

  // The scores that earn one, two and three stars.
  static const starScores = [50, 75, 100];

  final String id;
  final int number;
  final String title;
  final String composer;
  final LevelTierEnum tier;

  // How far from its time, in seconds, a note still counts in full.
  final double tolerance;

  final String file;

  // What the level's scores and fingering are kept under, as a song file's
  // are under its path.
  String get path => 'level:$id';

  static int starsFor(int score) =>
      starScores.where((needed) => score >= needed).length;
}
