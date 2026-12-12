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
      final now = DateTime.now();
      String two(int n) => n.toString().padLeft(2, '0');
      final name =
          '${_slug(session.title)}-${now.year}${two(now.month)}${two(now.day)}-'
          '${two(now.hour)}${two(now.minute)}${two(now.second)}.txt';
      return Result.success(
        await datasource.write(name, PlayedSessionTextModel.toText(session)),
      );
    } catch (e, s) {
      return Result.failure(SessionExportFailure(e, s));
    }
  }

  static String _slug(String title) {
    final slug = title
        .toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return slug.isEmpty
        ? 'session'
        : slug.substring(0, slug.length.clamp(0, 40));
  }

  @override
  Future<Result<void>> openFolder() async {
    try {
      await fileManager.open(datasource.folder);
      return const Result.success(null);
    } catch (e, s) {
      return Result.failure(SessionExportFailure(e, s));
    }
  }
}
