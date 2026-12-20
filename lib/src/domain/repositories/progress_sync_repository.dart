import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/progress/progress_sync_status_entity.dart';

abstract interface class ProgressSyncRepository {
  Future<Result<void>> start(String accountId);

  void stop();

  Future<Result<void>> syncNow();

  Future<Result<bool>> hasGuestProgress();

  Future<Result<void>> adoptGuestProgress(String accountId);

  void watch(void Function(ProgressSyncStatusEntity status) onStatus);

  void stopWatching();
}
