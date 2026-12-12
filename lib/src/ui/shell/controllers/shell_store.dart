import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/shell/screen_view_entity.dart';
import '../../practice/controllers/practice_tab_enum.dart';

class ShellStore extends ChangeNotifier {
  ScreenViewEntity _view = const ScreenViewEntity();
  bool _metronomeOpen = false;
  bool _viewPanelOpen = false;
  bool _sheetPanelOpen = false;
  bool _playbackPanelOpen = true;
  PracticeTabEnum _practiceTab = PracticeTabEnum.practice;

  PracticeTabEnum get practiceTab => _practiceTab;

  set practiceTab(PracticeTabEnum value) {
    _practiceTab = value;
    notifyListeners();
  }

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

  bool get practicePanelOpen => _view.practicePanelOpen;

  bool get playbackPanelOpen => _playbackPanelOpen;

  set playbackPanelOpen(bool value) {
    _playbackPanelOpen = value;
    notifyListeners();
  }
}
