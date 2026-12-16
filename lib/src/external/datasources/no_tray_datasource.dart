import '../../domain/dto/entities/app/tray_menu_entity.dart';
import 'tray_datasource.dart';

/// Phones, tablets and the web: no tray, and the system ends the app.
class NoTrayDatasource implements TrayDatasource {
  const NoTrayDatasource();

  @override
  bool get isSupported => false;

  @override
  void showIcon({
    required String iconAsset,
    required TrayMenuEntity menu,
    required bool menuOnClick,
    required void Function() onOpen,
    required void Function() onQuit,
  }) {}

  @override
  void removeIcon() {}

  @override
  void watchClose(void Function() onClose) {}

  @override
  void stopWatchingClose() {}

  @override
  void showWindow() {}

  @override
  void hideWindow() {}

  @override
  Future<void> quitApp() async {}
}
