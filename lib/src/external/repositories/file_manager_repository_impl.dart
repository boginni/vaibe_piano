import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/failures/local_files_failure.dart';
import '../../domain/repositories/file_manager_repository.dart';
import '../datasources/file_manager_datasource.dart';

class FileManagerRepositoryImpl implements FileManagerRepository {
  const FileManagerRepositoryImpl(this.fileManager);

  final FileManagerDatasource fileManager;

  @override
  Future<Result<bool>> canOpenFolders() async {
    try {
      return Result.success(fileManager.canOpenFolders);
    } catch (e, s) {
      return Result.failure(LocalFilesFailure(e, s));
    }
  }
}
