import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../../domain/dto/entities/scoring/score_attempt_entity.dart';
import '../../../domain/repositories/score_attempt_repository.dart';
import 'scoring_store.dart';

class ScoringController {
  const ScoringController(this.repository, {required this.store});

  final ScoreAttemptRepository repository;
  final ScoringStore store;

  /// Shows the scores of the song open, or of none.
  Future<void> open(String? path) async {
    store.attempts = const [];

    if (path == null) {
      store.failure = null;

      return;
    }

    final result = await repository.list(path);

    _checkResult(result);
    store.attempts = result.success;
  }

  Future<void> save(String path, ScoreAttemptEntity attempt) async {
    _checkResult(await repository.save(path, attempt));
    await open(path);
  }

  Future<void> delete(String path, ScoreAttemptEntity attempt) async {
    _checkResult(await repository.delete(path, attempt));
    await open(path);
  }

  void _checkResult(Result<Object?> result) {
    store.failure = result.isFailure ? result.failure : null;

    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
