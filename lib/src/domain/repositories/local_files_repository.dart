import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/local_files/local_folder_enum.dart';

abstract interface class LocalFilesRepository {
  /// Before anything saved is read: where it is kept is settled here.
  Future<Result<void>> prepare();

  Future<Result<Map<LocalFolderEnum, String>>> folders();

  /// Shows it in the system's file manager.
  Future<Result<void>> open(LocalFolderEnum folder);
}
