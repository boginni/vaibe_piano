import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/shell/opened_file_entity.dart';

import '../../../domain/dto/entities/shell/screen_view_entity.dart';
import '../../settings/controllers/settings_tab_enum.dart';

class ShellStore extends ChangeNotifier {
  ScreenViewEntity _view = const ScreenViewEntity();
  StreamSubscription<Result<OpenedFileEntity>>? openedFiles;
  bool _metronomeOpen = false;
  bool _viewPanelOpen = false;
  bool _sheetPanelOpen = false;
  bool _playbackPanelOpen = true;
  SettingsTabEnum _settingsTab = SettingsTabEnum.general;

  bool playbackDue = false;

  SettingsTabEnum get settingsTab => _settingsTab;

  set settingsTab(SettingsTabEnum newSettingsTab) {
    _settingsTab = newSettingsTab;
    notifyListeners();
  }

  ScreenViewEntity get view => _view;

  set view(ScreenViewEntity newView) {
    _view = newView;
    notifyListeners();
  }

  bool get viewPanelOpen => _viewPanelOpen;

  set viewPanelOpen(bool isViewPanelOpen) {
    _viewPanelOpen = isViewPanelOpen;
    notifyListeners();
  }

  bool get sheetPanelOpen => _sheetPanelOpen;

  set sheetPanelOpen(bool isSheetPanelOpen) {
    _sheetPanelOpen = isSheetPanelOpen;
    notifyListeners();
  }

  bool get metronomeOpen => _metronomeOpen;

  set metronomeOpen(bool isMetronomeOpen) {
    _metronomeOpen = isMetronomeOpen;
    notifyListeners();
  }

  bool get practicePanelOpen => _view.practicePanelOpen;

  bool get playbackPanelOpen => _playbackPanelOpen;

  set playbackPanelOpen(bool isPlaybackPanelOpen) {
    _playbackPanelOpen = isPlaybackPanelOpen;
    notifyListeners();
  }
}
