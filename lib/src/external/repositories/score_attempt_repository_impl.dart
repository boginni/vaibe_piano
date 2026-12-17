import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/scoring/score_attempt_entity.dart';
import '../../domain/failures/score_attempts_failure.dart';
import '../../domain/repositories/score_attempt_repository.dart';
import '../datasources/score_attempts_datasource.dart';
import '../dto/models/score_attempt_model.dart';

class ScoreAttemptRepositoryImpl implements ScoreAttemptRepository {
  const ScoreAttemptRepositoryImpl(this.datasource);

  final ScoreAttemptsDatasource datasource;

  @override
  Future<Result<List<ScoreAttemptEntity>>> list(String path) async {
    try {
      return Result.success(
        ScoreAttemptModel.listOfSong(await datasource.read(), path),
      );
    } catch (e, s) {
      return Result.failure(ScoreAttemptsFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(String path, ScoreAttemptEntity attempt) async {
    try {
      final attemptsByPath = await datasource.read();

      final attempts = ScoreAttemptModel.listOfSong(attemptsByPath, path);

      final otherAttempts = attempts.where(
        (savedAttempt) => savedAttempt != attempt,
      );

      attemptsByPath[path] = [
        ScoreAttemptModel.toJson(attempt),

        for (final savedAttempt in otherAttempts)
          ScoreAttemptModel.toJson(savedAttempt),
      ];

      await datasource.write(attemptsByPath);

      return const Result.success();
    } catch (e, s) {
      return Result.failure(ScoreAttemptsFailure(e, s));
    }
  }

  @override
  Future<Result<void>> delete(String path, ScoreAttemptEntity attempt) async {
    try {
      final attemptsByPath = await datasource.read();

      final attempts = ScoreAttemptModel.listOfSong(attemptsByPath, path);

      final keptAttempts = attempts.where(
        (savedAttempt) => savedAttempt != attempt,
      );

      attemptsByPath[path] = [
        for (final savedAttempt in keptAttempts)
          ScoreAttemptModel.toJson(savedAttempt),
      ];

      await datasource.write(attemptsByPath);

      return const Result.success();
    } catch (e, s) {
      return Result.failure(ScoreAttemptsFailure(e, s));
    }
  }
}
