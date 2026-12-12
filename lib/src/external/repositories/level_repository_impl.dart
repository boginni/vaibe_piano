import 'dart:math' as math;

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/levels/level_progress_entity.dart';
import '../../domain/failures/levels_failure.dart';
import '../../domain/repositories/level_repository.dart';
import '../datasources/levels_datasource.dart';
import '../datasources/score_attempts_datasource.dart';
import '../dto/models/level_model.dart';
import '../dto/models/score_attempt_model.dart';

class LevelRepositoryImpl implements LevelRepository {
  const LevelRepositoryImpl(this.levels, this.attempts);

  final LevelsDatasource levels;
  final ScoreAttemptsDatasource attempts;

  @override
  Future<Result<List<LevelProgressEntity>>> list() async {
    try {
      final saved = await attempts.read();
      return Result.success([
        for (final (i, json) in (await levels.read()).indexed)
          _progress(json, i + 1, saved),
      ]);
    } catch (e, s) {
      return Result.failure(LevelsFailure(e, s));
    }
  }

  static LevelProgressEntity _progress(
    Map<String, dynamic> json,
    int number,
    Map<String, List<Map<String, dynamic>>> saved,
  ) {
    final level = LevelModel.fromJson(json, number: number);
    final scores = [
      for (final attempt in saved[level.path] ?? const <Map<String, dynamic>>[])
        ScoreAttemptModel.fromJson(attempt).score,
    ];
    return LevelProgressEntity(
      level: level,
      best: scores.isEmpty ? null : scores.reduce(math.max),
      attempts: scores.length,
    );
  }
}
