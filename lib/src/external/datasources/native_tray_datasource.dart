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
    final openMenuItem = MenuItem.createWithLabelAndType(
      menu.open,
      MenuItemType.normal,
    );
    final quitMenuItem = MenuItem.createWithLabelAndType(
      menu.quit,
      MenuItemType.normal,
    );

    final hasMissingPart =
        icon == null ||
        nativeMenu == null ||
        openMenuItem == null ||
        quitMenuItem == null;

    if (hasMissingPart) {
      throw StateError('The tray icon could not be made');
    }

    openMenuItem.addListener((event) {
      if (event is MenuItemClickedEvent) {
        onOpen();
      }
    });
    quitMenuItem.addListener((event) {
      if (event is MenuItemClickedEvent) {
        onQuit();
      }
    });
    nativeMenu
      ..addItem(openMenuItem)
      ..addSeparator()
      ..addItem(quitMenuItem);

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
      ..items = [openMenuItem, quitMenuItem]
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

    for (final menuItem in store.items) {
      menuItem.dispose();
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
