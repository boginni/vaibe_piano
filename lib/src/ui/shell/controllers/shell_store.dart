import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/shell/screen_view_entity.dart';
import '../../settings/controllers/settings_tab_enum.dart';

class ShellStore extends ChangeNotifier {
  ScreenViewEntity _view = const ScreenViewEntity();
  bool _metronomeOpen = false;
  bool _viewPanelOpen = false;
  bool _sheetPanelOpen = false;
  bool _playbackPanelOpen = true;
  SettingsTabEnum _settingsTab = SettingsTabEnum.general;

  /// Whether the count-in heard leads to playback, not to what you play.
  /// Read on the notes' path, so nothing listens.
  bool playbackDue = false;

  SettingsTabEnum get settingsTab => _settingsTab;

  set settingsTab(SettingsTabEnum value) {
    _settingsTab = value;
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
