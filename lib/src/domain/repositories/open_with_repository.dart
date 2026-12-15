import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/shell/opened_file_entity.dart';

/// The song and SoundFont files the system gives the app: "Open with" in a
/// file manager, or a file passed when it starts.
abstract interface class OpenWithRepository {
  /// The file the app was started to open, or null when it was started by
  /// itself.
  Future<Result<OpenedFileEntity?>> launchFile();

  /// Each file sent to the app while it runs: the system starts no second
  /// copy of it.
  void watch({
    required void Function(OpenedFileEntity file) onFile,
    required void Function(Failure failure) onFailure,
  });

  void stopWatching();
}
