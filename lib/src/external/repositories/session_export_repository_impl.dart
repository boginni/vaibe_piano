import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/blank_sheet/played_session_entity.dart';
import '../../domain/failures/session_export_failure.dart';
import '../../domain/repositories/session_export_repository.dart';
import '../datasources/file_manager_datasource.dart';
import '../datasources/session_export_datasource.dart';
import '../dto/models/played_session_text_model.dart';

class SessionExportRepositoryImpl implements SessionExportRepository {
  const SessionExportRepositoryImpl(this.datasource, this.fileManager);

  final SessionExportDatasource datasource;
  final FileManagerDatasource fileManager;

  @override
  Future<Result<String>> export(PlayedSessionEntity session) async {
    try {
      final sessionText = PlayedSessionTextModel(session);
      final path = await datasource.write(
        sessionText.fileName(writtenAt: DateTime.now()),
        sessionText.toText(),
      );

      return Result.success(path);
    } catch (e, s) {
      return Result.failure(SessionExportFailure(e, s));
    }
  }

  @override
  bool get canOpenFolder => fileManager.canOpenFolders;

  @override
  Future<Result<void>> openFolder() async {
    try {
      await fileManager.open(await datasource.folder());
      return const Result.success(null);
    } catch (e, s) {
      return Result.failure(SessionExportFailure(e, s));
    }
  }
}
