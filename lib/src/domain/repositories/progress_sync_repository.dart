import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/progress/progress_sync_status_entity.dart';

/// Brings what is kept on this computer (the practice history, the scores
/// saved, the songs' places and fingerings) and what is kept online together.
abstract interface class ProgressSyncRepository {
  /// Syncs now, and from then on as things change, until `stop`.
  Future<Result<void>> start(String accountId);

  void stop();

  Future<Result<void>> syncNow();

  /// Whether a guest practised here before signing in: the player is asked
  /// whether it is theirs.
  Future<Result<bool>> hasGuestProgress();

  Future<Result<void>> adoptGuestProgress(String accountId);

  void watch(void Function(ProgressSyncStatusEntity status) onStatus);

  void stopWatching();
}
