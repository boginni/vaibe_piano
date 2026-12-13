import 'level_entity.dart';

class LevelProgressEntity {
  const LevelProgressEntity({
    required this.level,
    this.best,
    this.attempts = 0,
  });

  final LevelEntity level;

  /// The best of the attempts saved, null before one is.
  final int? best;
  final int attempts;

  int get stars => LevelEntity.starsFor(best ?? 0);
}
