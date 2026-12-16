import 'package:flutter/foundation.dart';

class AppStore extends ChangeNotifier {
  /// While it asks whether to quit, closing the window again asks nothing
  /// more.
  bool askingToQuit = false;

  bool _dontAskAgain = false;

  /// Ticked in the quit dialog: quitting then turns "Keep open" off.
  bool get dontAskAgain => _dontAskAgain;

  set dontAskAgain(bool value) {
    _dontAskAgain = value;
    notifyListeners();
  }
}
