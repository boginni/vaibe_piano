import 'dart:async';

import 'package:metronome/metronome.dart';

import '../../../domain/dto/entities/metronome/metronome_rhythm_enum.dart';
import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import '../../../domain/repositories/metronome_repository.dart';
import 'metronome_store.dart';
import 'records/song_tempo_record.dart';

class MetronomeController {
  const MetronomeController(this.repository, {required this.store});

  final MetronomeRepository repository;
  final MetronomeStore store;

  Future<void> init() async {
    final result = await repository.load();

    if (result.isFailure) {
      result.failure.throwError();
    }

    store.settings = result.success;
  }

  /// While it follows the music, stopping it is letting go of the music.
  void toggleRunning() {
    if (store.following) {
      setSync(false);

      return;
    }

    if (store.running) {
      stop();

      return;
    }

    start();
  }

  void start() {
    store
      ..previewing = null
      ..running = true
      ..currentBeat = null;
    repository.start(
      store.settings,
      onBeat: (beat) => store.currentBeat = beat,
    );
  }

  void stop() {
    repository.stop();
    store
      ..previewing = null
      ..running = false
      ..currentBeat = null
      ..countingIn = null;
  }

  /// Counts the beats chosen, at the music's tempo, and completes when it is
  /// time to start: at once when none are. False when stopped on the way. A
  /// metronome running before goes on after it, from the same beat.
  Future<bool> countIn() async {
    if (store.settings.countIn == 0) {
      return true;
    }

    store.previewing = null;
    final countResult = await repository.countIn(
      store.atSong,
      onBeat: (beat, beatsLeft) => store
        ..countingIn = beatsLeft
        ..currentBeat = beat,
    );

    if (countResult.isFailure) {
      countResult.failure.throwError();
    }

    final started = countResult.success;

    if (started) {
      store
        ..countingIn = null
        ..currentBeat = null;

      if (store.running && store.following == false) {
        start();
      }
    }

    return started;
  }

  void stopCountIn() {
    if (store.countingIn == null) {
      return;
    }

    final running = store.running;

    stop();

    if (running) {
      start();
    }
  }

  void previewSound(MetronomeTickSoundEnum sound) =>
      _previewOption(sound, store.settings.copyWith(tickSound: sound));

  void previewRhythm(MetronomeRhythmEnum rhythm) =>
      _previewOption(rhythm, store.settings.copyWith(rhythm: rhythm));

  /// A bar of it, up to the next one's first beat, nothing set. Asked again
  /// it stops. There is one clock, so a metronome running goes on after it.
  void _previewOption(Enum option, MetronomeSettingsEntity settings) {
    if (store.countingIn != null) {
      return;
    }

    if (store.previewing == option) {
      stopPreview();

      return;
    }

    store.previewing = option;
    var bars = 0;

    repository.start(
      settings,
      onBeat: (beat) {
        if (beat != 0) {
          return;
        }

        final hasPlayedBar = bars++ > 0;

        if (hasPlayedBar) {
          stopPreview();
        }
      },
    );
  }

  void stopPreview() {
    if (store.previewing == null) {
      return;
    }

    store.previewing = null;
    store.running ? start() : repository.stop();
  }

  void setSong({required int bpm, required int beatsPerBar}) {
    store.song = SongTempoRecord(bpm: bpm, beatsPerBar: beatsPerBar);
    _stopOwnClock();
  }

  void clearSong() {
    store
      ..song = null
      ..currentBeat = null;
  }

  void setSync(bool on) {
    _keepSettings(store.settings.copyWith(syncWithSong: on));
    _stopOwnClock();
    store.currentBeat = null;
  }

  void _stopOwnClock() {
    if (store.following && store.running) {
      stop();
    }
  }

  /// The music went from one place to another, in beats.
  void musicMoved(double startQuarters, double endQuarters) {
    if (store.following == false) {
      return;
    }

    final settings = store.heard;
    final clicksPerQuarter = settings.clicksPerSongBeat;

    int? beat;

    for (final tick in MetronomeTick.between(
      settings.tempo,
      from: startQuarters * clicksPerQuarter,
      to: endQuarters * clicksPerQuarter,
    )) {
      repository.playTick(settings, tick);

      if (tick.isBeat) {
        beat = tick.beat;
      }
    }

    if (beat != null) {
      store.currentBeat = beat;
    }
  }

  void setBpm(int bpm) => _updateSettings(store.settings.copyWith(bpm: bpm));

  void setBeatsPerBar(int beatsPerBar) =>
      _updateSettings(store.settings.copyWith(beatsPerBar: beatsPerBar));

  void setTickSound(MetronomeTickSoundEnum tickSound) =>
      _updateSettings(store.settings.copyWith(tickSound: tickSound));

  void setRhythm(MetronomeRhythmEnum rhythm) =>
      _updateSettings(store.settings.copyWith(rhythm: rhythm));

  void setAccent(bool accent) =>
      _updateSettings(store.settings.copyWith(accent: accent));

  void setVolume(double volume) =>
      _updateSettings(store.settings.copyWith(volume: volume));

  void setClicksPerSongBeat(int clicks) {
    _keepSettings(store.settings.copyWith(clicksPerSongBeat: clicks));

    if (store.following) {
      store.currentBeat = null;
    }
  }

  void setCountIn(int beats) =>
      _keepSettings(store.settings.copyWith(countIn: beats));

  void _updateSettings(MetronomeSettingsEntity settings) {
    stopPreview();
    _keepSettings(settings);

    if (store.running) {
      repository.update(settings);
    }
  }

  void _keepSettings(MetronomeSettingsEntity settings) {
    store.settings = settings;
    unawaited(_saveSettings(settings));
  }

  Future<void> _saveSettings(MetronomeSettingsEntity settings) async {
    final result = await repository.save(settings);

    if (result.isFailure) {
      result.failure.throwError();
    }
  }

  Future<void> keepNow() async {
    final result = await repository.flush();

    if (result.isFailure) {
      result.failure.throwError();
    }
  }
}
