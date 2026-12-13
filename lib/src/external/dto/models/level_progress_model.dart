import 'dart:math' as math;

import '../../../domain/dto/entities/levels/level_progress_entity.dart';
import 'level_model.dart';
import 'score_attempt_model.dart';

class LevelProgressModel extends LevelProgressEntity {
  const LevelProgressModel({required super.level, super.best, super.attempts});

  factory LevelProgressModel.fromJson(
    Map<String, dynamic> levelJson, {
    required int number,
    required Map<String, List<Map<String, dynamic>>> attemptsByPath,
  }) {
    final level = LevelModel.fromJson(levelJson, number: number);
    final scores = [
      for (final attempt in ScoreAttemptModel.listOfSong(
        attemptsByPath,
        level.path,
      ))
        attempt.score,
    ];

    return LevelProgressModel(
      level: level,
      best: scores.isEmpty ? null : scores.reduce(math.max),
      attempts: scores.length,
    );
  }
}
