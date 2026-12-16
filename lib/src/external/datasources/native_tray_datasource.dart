import 'dart:ui' show AppExitType;

import 'package:flutter/services.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../../domain/dto/entities/app/tray_menu_entity.dart';
import '../stores/native_tray_store.dart';
import 'tray_datasource.dart';

/// macOS, Windows and Linux, through nativeapi (tray_manager,
/// window_manager).
class NativeTrayDatasource implements TrayDatasource {
  const NativeTrayDatasource({required this.store});

  final NativeTrayStore store;

  @override
  bool get isSupported => TrayManager.instance.isSupported();

  @override
  void showIcon({
    required String iconAsset,
    required TrayMenuEntity menu,
    required bool menuOnClick,
    required void Function() onOpen,
    required void Function() onQuit,
  }) {
    removeIcon();

    final icon = TrayIcon.create();
    final image = ImageAsset.fromAsset(iconAsset);
    final nativeMenu = Menu.create();
    final open = MenuItem.createWithLabelAndType(
      menu.open,
      MenuItemType.normal,
    );
    final quit = MenuItem.createWithLabelAndType(
      menu.quit,
      MenuItemType.normal,
    );

    if (icon == null || nativeMenu == null || open == null || quit == null) {
      throw StateError('The tray icon could not be made');
    }

    open.addListener((event) {
      if (event is MenuItemClickedEvent) {
        onOpen();
      }
    });
    quit.addListener((event) {
      if (event is MenuItemClickedEvent) {
        onQuit();
      }
    });
    nativeMenu
      ..addItem(open)
      ..addSeparator()
      ..addItem(quit);

    if (image != null) {
      icon.icon = image;
    }

    icon
      ..setTooltip(menu.tooltip)
      ..setContextMenu(nativeMenu)
      ..setContextMenuTrigger(
        menuOnClick
            ? ContextMenuTrigger.clicked
            : ContextMenuTrigger.rightClicked,
      )
      ..setVisible(true);

    store
      ..icon = icon
      ..image = image
      ..menu = nativeMenu
      ..items = [open, quit]
      ..iconListener = menuOnClick
          ? null
          : icon.addListener((event) {
              if (event is TrayIconClickedEvent ||
                  event is TrayIconDoubleClickedEvent) {
                onOpen();
              }
            });
  }

  @override
  void removeIcon() {
    final icon = store.icon;
    final listener = store.iconListener;

    if (icon != null) {
      if (listener != null) {
        icon.removeListener(listener);
      }

      icon
        ..setVisible(false)
        ..dispose();
    }

    store.menu?.dispose();
    store.image?.dispose();

    for (final item in store.items) {
      item.dispose();
    }

    store
      ..icon = null
      ..image = null
      ..menu = null
      ..items = []
      ..iconListener = null;
  }

  @override
  void watchClose(void Function() onClose) {
    stopWatchingClose();

    final window = WindowManager.instance.getCurrent();

    if (window == null) {
      throw StateError('The app has no window to keep');
    }

    store
      ..window = window
      ..closeListener = window.addListener((event) {
        if (event is WindowCloseRequestedEvent) {
          event.request.cancel();
          onClose();
        }
      });
  }

  @override
  void stopWatchingClose() {
    final listener = store.closeListener;

    if (listener != null) {
      store.window?.removeListener(listener);
    }

    store.closeListener = null;
  }

  @override
  void showWindow() {
    final window = store.window ?? WindowManager.instance.getCurrent();

    if (window == null) {
      return;
    }

    if (window.isMinimized) {
      window.restore();
    }

    window
      ..show()
      ..focus();
  }

  @override
  void hideWindow() {
    (store.window ?? WindowManager.instance.getCurrent())?.hide();
  }

  @override
  Future<void> quitApp() async {
    await ServicesBinding.instance.exitApplication(AppExitType.cancelable);
  }
}
