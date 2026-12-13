import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/progress/practice_record_entity.dart';

/// On this computer, and all it needs: works offline and for a guest.
abstract interface class PracticeHistoryRepository {
  Future<Result<void>> add(PracticeRecordEntity record);

  /// Latest first; of one song, or of all.
  Future<Result<List<PracticeRecordEntity>>> records({String? songId});
}
