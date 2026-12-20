import '../../domain/dto/entities/app/tray_menu_entity.dart';
import 'this_platform_tray_datasource.dart'
    if (dart.library.io) 'this_platform_tray_datasource_io.dart'
    if (dart.library.js_interop) 'this_platform_tray_datasource_web.dart'
    as this_platform;

abstract interface class TrayDatasource {
  /// QUIRK: a conditional import; the tray's FFI can't build for the web.
  static TrayDatasource forThisPlatform() => this_platform.trayDatasource();

  bool get isSupported;

  /// Shows the icon; with [doesClickOpenMenu], a click opens its menu.
  ///
  /// Otherwise a click calls [onOpen] and the menu is on the right button.
  void showIcon({
    required String iconAsset,
    required TrayMenuEntity menu,
    required bool doesClickOpenMenu,
    required void Function() onOpen,
    required void Function() onQuit,
  });

  void removeIcon();

  /// Calls [onClose] whenever the window is closed, keeping it open.
  void watchClose(void Function() onClose);

  void stopWatchingClose();

  void showWindow();

  void hideWindow();

  Future<void> quitApp();
}
