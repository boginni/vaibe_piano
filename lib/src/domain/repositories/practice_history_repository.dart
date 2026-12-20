import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/progress/practice_record_entity.dart';

abstract interface class PracticeHistoryRepository {
  Future<Result<void>> add(PracticeRecordEntity record);

  Future<Result<List<PracticeRecordEntity>>> records({String? songId});
}
