import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/local_files/local_folder_enum.dart';

abstract interface class LocalFilesRepository {
  Future<Result<void>> prepare();

  Future<Result<Map<LocalFolderEnum, String>>> folders();

  Future<Result<void>> open(LocalFolderEnum folder);
}
