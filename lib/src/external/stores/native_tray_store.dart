import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

/// QUIRK: the native objects are kept so they aren't freed while shown.
class NativeTrayStore {
  TrayIcon? icon;
  Image? image;
  Menu? menu;
  List<MenuItem> items = [];
  ListenerId? iconListener;
  Window? window;
  ListenerId? closeListener;
}
