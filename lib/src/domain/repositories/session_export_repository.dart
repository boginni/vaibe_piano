import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/blank_sheet/played_session_entity.dart';

abstract interface class SessionExportRepository {
  /// Writes the session as text to a new file; its path.
  Future<Result<String>> export(PlayedSessionEntity session);

  /// Shows the folder the exports go to.
  Future<Result<void>> openFolder();
}
