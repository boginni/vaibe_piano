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
      return Result.success(_of(await datasource.read(), path));
    } catch (e, s) {
      return Result.failure(ScoreAttemptsFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(String path, ScoreAttemptEntity attempt) => _change(
    path,
    (attempts) => [attempt, ...attempts.where((a) => a != attempt)],
  );

  @override
  Future<Result<void>> delete(String path, ScoreAttemptEntity attempt) =>
      _change(path, (attempts) => [...attempts.where((a) => a != attempt)]);

  Future<Result<void>> _change(
    String path,
    List<ScoreAttemptEntity> Function(List<ScoreAttemptEntity> attempts) change,
  ) async {
    try {
      final all = await datasource.read();
      all[path] = [
        for (final attempt in change(_of(all, path)))
          ScoreAttemptModel.toJson(attempt),
      ];
      await datasource.write(all);
      return const Result.success();
    } catch (e, s) {
      return Result.failure(ScoreAttemptsFailure(e, s));
    }
  }

  static List<ScoreAttemptEntity> _of(
    Map<String, List<Map<String, dynamic>>> all,
    String path,
  ) => [
    for (final json in all[path] ?? const <Map<String, dynamic>>[])
      ScoreAttemptModel.fromJson(json),
  ];
}
