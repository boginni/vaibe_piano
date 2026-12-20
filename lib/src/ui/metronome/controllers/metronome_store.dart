import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:metronome/metronome.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import 'records/song_tempo_record.dart';

class MetronomeStore extends ChangeNotifier {
  MetronomeSettingsEntity _settings = const MetronomeSettingsEntity();
  SongTempoRecord? _song;
  bool _running = false;
  int? _currentBeat;
  int? _countingIn;
  Enum? _previewing;
  int previewedBars = 0;
  StreamSubscription<Result<MetronomeTick>>? beats;

  MetronomeSettingsEntity get settings => _settings;

  set settings(MetronomeSettingsEntity newSettings) {
    _settings = newSettings;
    notifyListeners();
  }

  SongTempoRecord? get song => _song;

  set song(SongTempoRecord? newSong) {
    _song = newSong;
    notifyListeners();
  }

  bool get running => _running;

  set running(bool isRunning) {
    _running = isRunning;
    notifyListeners();
  }

  int? get currentBeat => _currentBeat;

  set currentBeat(int? newCurrentBeat) {
    _currentBeat = newCurrentBeat;
    notifyListeners();
  }

  int? get countingIn => _countingIn;

  set countingIn(int? newCountingIn) {
    _countingIn = newCountingIn;
    notifyListeners();
  }

  Enum? get previewing => _previewing;

  set previewing(Enum? newPreviewing) {
    _previewing = newPreviewing;
    notifyListeners();
  }

  bool get following => _settings.syncWithSong && _song != null;

  bool get on => _running || following;

  MetronomeSettingsEntity get heard =>
      following ? atSong.withClicksAsBeats : _settings;

  MetronomeSettingsEntity get inSongBeats => following ? atSong : _settings;

  MetronomeSettingsEntity get atSong => switch (_song) {
    final song? => _settings.at(
      bpm: song.bpm,
      beatsPerBar: song.beatsPerBar,
    ),
    null => _settings,
  };
}
