import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/metronome_settings_entity.dart';

class MetronomeStore extends ChangeNotifier {
  MetronomeSettingsEntity _settings = const MetronomeSettingsEntity();
  bool _running = false;
  int? _beat;
  bool _following = false;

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

  // The beat of the bar that last sounded; null until one sounds.
  int? get beat => _beat;

  set beat(int? value) {
    _beat = value;
    notifyListeners();
  }

  // Clicking on a song's beats, as its cursor passes them, instead of on
  // its own clock.
  bool get following => _following;

  set following(bool value) {
    _following = value;
    notifyListeners();
  }
}
