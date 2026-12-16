import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/app/tray_menu_entity.dart';

/// Keeping the app running with its window closed ("Keep open"): an icon in
/// the menu bar or the system tray opens the window again or quits. Only on
/// the desktops.
abstract interface class TrayRepository {
  /// Puts the icon up; from then on closing the window hides it.
  Future<Result<void>> keepRunning(TrayMenuEntity menu);

  /// Takes the icon down; closing the window quits again.
  Future<Result<void>> stopKeepingRunning();

  /// Whether a request to quit should only hide the window: kept running,
  /// not quitting from the icon, and not on macOS, where that request is
  /// Cmd+Q or the Dock's Quit, the player's own.
  bool get hidesOnExitRequest;

  Future<Result<void>> hideWindow();
}
