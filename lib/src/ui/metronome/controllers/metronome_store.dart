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

  /// As set by hand: a song never changes them.
  MetronomeSettingsEntity get settings => _settings;

  set settings(MetronomeSettingsEntity value) {
    _settings = value;
    notifyListeners();
  }

  /// The tempo of the music it can sync with; null when there is none.
  SongTempoRecord? get song => _song;

  set song(SongTempoRecord? value) {
    _song = value;
    notifyListeners();
  }

  /// Whether its own clock runs.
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

  /// The beats left to count before the start; null when not counting in.
  int? get countingIn => _countingIn;

  set countingIn(int? value) {
    _countingIn = value;
    notifyListeners();
  }

  /// The sound or the rhythm being tried, null when none is.
  Enum? get previewing => _previewing;

  set previewing(Enum? value) {
    _previewing = value;
    notifyListeners();
  }

  bool get following => _settings.syncWithSong && _song != null;

  bool get on => _running || following;

  /// As heard: at the song's tempo, times the clicks chosen per beat, while it
  /// follows one.
  MetronomeSettingsEntity get heard =>
      following ? atSong.withClicksAsBeats : _settings;

  /// As [heard], but in the song's own beats while it follows one.
  MetronomeSettingsEntity get inSongBeats => following ? atSong : _settings;

  MetronomeSettingsEntity get atSong => switch (_song) {
    final song? => _settings.at(
      bpm: song.bpm,
      beatsPerBar: song.beatsPerBar,
    ),
    null => _settings,
  };
}
