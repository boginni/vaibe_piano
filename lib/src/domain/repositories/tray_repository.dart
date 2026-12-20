import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/app/tray_menu_entity.dart';

abstract interface class TrayRepository {
  Future<Result<void>> keepRunning(TrayMenuEntity menu);

  Future<Result<void>> stopKeepingRunning();

  Future<Result<bool>> hidesOnExitRequest();

  Future<Result<void>> hideWindow();
}
