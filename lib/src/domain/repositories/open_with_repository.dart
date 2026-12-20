import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/shell/opened_file_entity.dart';

abstract interface class OpenWithRepository {
  Future<Result<OpenedFileEntity?>> launchFile();

  void watch({
    required void Function(OpenedFileEntity file) onFile,
    required void Function(Failure failure) onFailure,
  });

  void stopWatching();

  Future<Result<void>> registerWithSystem();
}
