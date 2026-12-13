import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/scoring/score_attempt_entity.dart';

abstract interface class ScoreAttemptRepository {
  /// The attempts saved of a song, latest first.
  Future<Result<List<ScoreAttemptEntity>>> list(String path);

  Future<Result<void>> save(String path, ScoreAttemptEntity attempt);

  Future<Result<void>> delete(String path, ScoreAttemptEntity attempt);
}
