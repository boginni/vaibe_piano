import '../../domain/dto/entities/app/tray_menu_entity.dart';
import 'this_platform_tray_datasource.dart'
    if (dart.library.io) 'this_platform_tray_datasource_io.dart'
    if (dart.library.js_interop) 'this_platform_tray_datasource_web.dart'
    as this_platform;

/// The tray icon and the app's window, as the desktops have them.
abstract interface class TrayDatasource {
  /// Picked by a conditional import: the native tray goes through FFI, which
  /// can't be built for the web.
  static TrayDatasource forThisPlatform() => this_platform.trayDatasource();

  bool get isSupported;

  /// [menuOnClick]: a click opens the menu, as on macOS; else a click calls
  /// [onOpen] and the menu is on the right button.
  void showIcon({
    required String iconAsset,
    required TrayMenuEntity menu,
    required bool menuOnClick,
    required void Function() onOpen,
    required void Function() onQuit,
  });

  void removeIcon();

  /// Each time the window is closed, it stays and [onClose] is called.
  void watchClose(void Function() onClose);

  void stopWatchingClose();

  void showWindow();

  void hideWindow();

  /// Asks the app to quit, as closing its last window does.
  Future<void> quitApp();
}
