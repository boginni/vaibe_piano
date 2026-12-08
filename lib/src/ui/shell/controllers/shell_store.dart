import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/shell/screen_view_entity.dart';

class ShellStore extends ChangeNotifier {
  ScreenViewEntity _view = const ScreenViewEntity();
  bool _metronomeOpen = false;
  bool _viewPanelOpen = false;
  bool _sheetPanelOpen = false;
  bool _practicePanelOpen = false;
  bool _playbackPanelOpen = true;

  ScreenViewEntity get view => _view;

  set view(ScreenViewEntity value) {
    _view = value;
    notifyListeners();
  }

  bool get viewPanelOpen => _viewPanelOpen;

  set viewPanelOpen(bool value) {
    _viewPanelOpen = value;
    notifyListeners();
  }

  bool get sheetPanelOpen => _sheetPanelOpen;

  set sheetPanelOpen(bool value) {
    _sheetPanelOpen = value;
    notifyListeners();
  }

  bool get metronomeOpen => _metronomeOpen;

  set metronomeOpen(bool value) {
    _metronomeOpen = value;
    notifyListeners();
  }

  bool get practicePanelOpen => _practicePanelOpen;

  set practicePanelOpen(bool value) {
    _practicePanelOpen = value;
    notifyListeners();
  }

  bool get playbackPanelOpen => _playbackPanelOpen;

  set playbackPanelOpen(bool value) {
    _playbackPanelOpen = value;
    notifyListeners();
  }
}
