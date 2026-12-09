import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';

class MetronomeStore extends ChangeNotifier {
  MetronomeSettingsEntity _settings = const MetronomeSettingsEntity();
  bool _running = false;
  int? _currentBeat;
  bool _followingSong = false;

  MetronomeSettingsEntity get settings => _settings;

  set settings(MetronomeSettingsEntity value) {
    _settings = value;
    notifyListeners();
  }

  bool get running => _running;

  set running(bool value) {
    _running = value;
    notifyListeners();
  }

  int? get currentBeat => _currentBeat;

  set currentBeat(int? value) {
    _currentBeat = value;
    notifyListeners();
  }

  bool get followingSong => _followingSong;

  set followingSong(bool value) {
    _followingSong = value;
    notifyListeners();
  }
}
