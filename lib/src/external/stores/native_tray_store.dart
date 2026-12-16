import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

/// The native objects behind the tray icon, kept so they aren't freed while
/// shown, and the window's close listener.
class NativeTrayStore {
  TrayIcon? icon;
  Image? image;
  Menu? menu;
  List<MenuItem> items = [];
  ListenerId? iconListener;
  Window? window;
  ListenerId? closeListener;
}
