import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/levels/level_progress_entity.dart';

abstract interface class LevelRepository {
  // Every level in order, with the best of its saved attempts.
  Future<Result<List<LevelProgressEntity>>> list();
}
