import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/levels/level_progress_entity.dart';

abstract interface class LevelRepository {
  Future<Result<List<LevelProgressEntity>>> list();
}
