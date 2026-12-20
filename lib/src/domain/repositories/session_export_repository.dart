import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/blank_sheet/played_session_entity.dart';

abstract interface class SessionExportRepository {
  Future<Result<String>> export(PlayedSessionEntity session);

  bool get canOpenFolder;

  Future<Result<void>> openFolder();
}
