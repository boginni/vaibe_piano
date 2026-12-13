import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/local_files/local_folder_enum.dart';
import '../../domain/failures/local_files_failure.dart';
import '../../domain/repositories/local_files_repository.dart';
import '../datasources/file_manager_datasource.dart';
import '../datasources/local_files_datasource.dart';
import '../datasources/session_export_datasource.dart';

class LocalFilesRepositoryImpl implements LocalFilesRepository {
  const LocalFilesRepositoryImpl(this.files, this.exports, this.fileManager);

  final LocalFilesDatasource files;
  final SessionExportDatasource exports;
  final FileManagerDatasource fileManager;

  @override
  Future<Result<void>> prepare() async {
    try {
      await files.prepare();
      return const Result.success();
    } catch (e, s) {
      return Result.failure(LocalFilesFailure(e, s));
    }
  }

  @override
  Future<Result<Map<LocalFolderEnum, String>>> folders() async {
    try {
      return Result.success({
        LocalFolderEnum.data: (await files.data()).path,
        LocalFolderEnum.soundFonts: (await files.soundFonts()).path,
        LocalFolderEnum.exports: exports.folder.path,
      });
    } catch (e, s) {
      return Result.failure(LocalFilesFailure(e, s));
    }
  }

  @override
  Future<Result<void>> open(LocalFolderEnum folder) async {
    try {
      final directory = switch (folder) {
        LocalFolderEnum.data => await files.data(),
        LocalFolderEnum.soundFonts => await files.soundFonts(),
        LocalFolderEnum.exports => exports.folder,
      };

      await fileManager.open(directory);
      return const Result.success();
    } catch (e, s) {
      return Result.failure(LocalFilesFailure(e, s));
    }
  }
}
