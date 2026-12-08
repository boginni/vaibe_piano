import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/practice_view_entity.dart';

abstract interface class PracticeViewRepository {
  // As saved; the defaults when nothing is.
  Future<Result<PracticeViewEntity>> load();

  Future<Result<void>> save(PracticeViewEntity view);
}
