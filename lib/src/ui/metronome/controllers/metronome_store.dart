import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';

class MetronomeStore extends ChangeNotifier {
  MetronomeSettingsEntity _settings = const MetronomeSettingsEntity();
  ({int bpm, int beatsPerBar})? _song;
  bool _running = false;
  int? _currentBeat;
  int? _countingIn;
  Enum? _previewing;

  // As set by hand: a song never changes them.
  MetronomeSettingsEntity get settings => _settings;

  set settings(MetronomeSettingsEntity value) {
    _settings = value;
    notifyListeners();
  }

  // The tempo of the music it can sync with; null when there is none.
  ({int bpm, int beatsPerBar})? get song => _song;

  set song(({int bpm, int beatsPerBar})? value) {
    _song = value;
    notifyListeners();
  }

  // Whether its own clock runs.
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

  // The beats left to count before the start; null when not counting in.
  int? get countingIn => _countingIn;

  set countingIn(int? value) {
    _countingIn = value;
    notifyListeners();
  }

  // The sound or the rhythm being tried, null when none is.
  Enum? get previewing => _previewing;

  set previewing(Enum? value) {
    _previewing = value;
    notifyListeners();
  }

  bool get following => _settings.syncWithSong && _song != null;

  bool get on => _running || following;

  // As heard: at the song's tempo while it follows one.
  MetronomeSettingsEntity get heard => following ? atSong : _settings;

  MetronomeSettingsEntity get atSong => switch (_song) {
    (:final bpm, :final beatsPerBar) => _settings.at(
      bpm: bpm,
      beatsPerBar: beatsPerBar,
    ),
    null => _settings,
  };
}
