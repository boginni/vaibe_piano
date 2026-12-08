import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/practice_view_entity.dart';

// How the practice screen is set out: the layout (kept between runs), and
// whether the metronome, the song and the settings panels are open.
class PracticeViewStore extends ChangeNotifier {
  PracticeViewEntity _view = const PracticeViewEntity();
  bool _metronomeOpen = false;
  bool _viewPanelOpen = false;
  bool _sheetPanelOpen = false;
  bool _practicePanelOpen = false;
  bool _playbackPanelOpen = true;

  PracticeViewEntity get view => _view;

  set view(PracticeViewEntity value) {
    _view = value;
    notifyListeners();
  }

  // How the song and the instrument are shown: a panel under the song bar,
  // as the metronome's.
  bool get viewPanelOpen => _viewPanelOpen;

  set viewPanelOpen(bool value) {
    _viewPanelOpen = value;
    notifyListeners();
  }

  // How the sheet is shown, with a song open: a panel of its own.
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
