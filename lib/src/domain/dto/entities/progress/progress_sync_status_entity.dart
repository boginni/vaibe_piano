import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'progress_sync_stage_enum.dart';

class ProgressSyncStatusEntity {
  const ProgressSyncStatusEntity({
    this.stage = ProgressSyncStageEnum.off,
    this.lastSyncedAt,
    this.failure,
  });

  final ProgressSyncStageEnum stage;
  final DateTime? lastSyncedAt;
  final Failure? failure;
}
