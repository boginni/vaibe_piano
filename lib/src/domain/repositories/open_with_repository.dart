import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/shell/opened_file_entity.dart';

abstract interface class OpenWithRepository {
  Future<Result<OpenedFileEntity?>> launchFile();

  Stream<Result<OpenedFileEntity>> watch();

  Future<Result<void>> registerWithSystem();
}
