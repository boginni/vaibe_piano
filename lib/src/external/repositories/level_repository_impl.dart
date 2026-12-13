import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/levels/level_progress_entity.dart';
import '../../domain/failures/levels_failure.dart';
import '../../domain/repositories/level_repository.dart';
import '../datasources/levels_datasource.dart';
import '../datasources/score_attempts_datasource.dart';
import '../dto/models/level_progress_model.dart';

class LevelRepositoryImpl implements LevelRepository {
  const LevelRepositoryImpl(this.levels, this.attempts);

  final LevelsDatasource levels;
  final ScoreAttemptsDatasource attempts;

  @override
  Future<Result<List<LevelProgressEntity>>> list() async {
    try {
      final attemptsByPath = await attempts.read();
      final levelJsons = await levels.read();

      return Result.success([
        for (var i = 0; i < levelJsons.length; i++)
          LevelProgressModel.fromJson(
            levelJsons[i],
            number: i + 1,
            attemptsByPath: attemptsByPath,
          ),
      ]);
    } catch (e, s) {
      return Result.failure(LevelsFailure(e, s));
    }
  }
}
