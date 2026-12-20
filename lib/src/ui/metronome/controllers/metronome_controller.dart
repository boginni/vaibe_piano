import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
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
    _listenToBeats();
    unawaited(_throwIfFailed(repository.start(store.settings)));
  }

  void _listenToBeats() {
    store.beats ??= repository.watchBeats().listen(_showBeat);
  }

  void _showBeat(Result<MetronomeTick> tickResult) {
    if (tickResult.isFailure) {
      tickResult.failure.throwError();
    }

    final tick = tickResult.success;
    final beatsLeft = tick.left;

    if (beatsLeft != null) {
      _showCountInBeat(tick, beatsLeft: beatsLeft);

      return;
    }

    if (store.previewing == null) {
      store.currentBeat = tick.beat;

      return;
    }

    if (tick.beat != 0) {
      return;
    }

    final hasPlayedBar = store.previewedBars++ > 0;

    if (hasPlayedBar) {
      stopPreview();
    }
  }

  void _showCountInBeat(MetronomeTick tick, {required int beatsLeft}) {
    if (store.countingIn == null) {
      return;
    }

    store
      ..countingIn = beatsLeft
      ..currentBeat = tick.beat;
  }

  Future<void> close() async {
    await store.beats?.cancel();
    store.beats = null;
  }

  void stop() {
    unawaited(_throwIfFailed(repository.stop()));
    store
      ..previewing = null
      ..running = false
      ..currentBeat = null
      ..countingIn = null;
  }

  Future<bool> countIn() async {
    if (store.settings.countIn == 0) {
      return true;
    }

    store
      ..previewing = null
      ..countingIn = store.atSong.countIn;
    _listenToBeats();
    final countResult = await repository.countIn(store.atSong);

    if (countResult.isFailure) {
      countResult.failure.throwError();
    }

    final hasStarted = countResult.success;

    if (hasStarted) {
      store
        ..countingIn = null
        ..currentBeat = null;

      if (store.running && store.following == false) {
        start();
      }
    }

    return hasStarted;
  }

  void stopCountIn() {
    if (store.countingIn == null) {
      return;
    }

    final isRunning = store.running;

    stop();

    if (isRunning) {
      start();
    }
  }

  void previewSound(MetronomeTickSoundEnum sound) =>
      _previewOption(sound, store.settings.copyWith(tickSound: sound));

  void previewRhythm(MetronomeRhythmEnum rhythm) =>
      _previewOption(rhythm, store.settings.copyWith(rhythm: rhythm));

  void _previewOption(Enum option, MetronomeSettingsEntity settings) {
    if (store.countingIn != null) {
      return;
    }

    if (store.previewing == option) {
      stopPreview();

      return;
    }

    store
      ..previewing = option
      ..previewedBars = 0;
    _listenToBeats();
    unawaited(_throwIfFailed(repository.start(settings)));
  }

  void stopPreview() {
    if (store.previewing == null) {
      return;
    }

    store.previewing = null;

    if (store.running) {
      start();
    } else {
      unawaited(_throwIfFailed(repository.stop()));
    }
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

  void setSync(bool isOn) {
    _keepSettings(store.settings.copyWith(syncWithSong: isOn));
    _stopOwnClock();
    store.currentBeat = null;
  }

  void _stopOwnClock() {
    if (store.following && store.running) {
      stop();
    }
  }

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
      unawaited(_throwIfFailed(repository.playTick(settings, tick)));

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

  void setAccent(bool hasAccent) =>
      _updateSettings(store.settings.copyWith(accent: hasAccent));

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
      unawaited(_throwIfFailed(repository.update(settings)));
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

  Future<void> _throwIfFailed(Future<Result<void>> clockWork) async {
    final workResult = await clockWork;

    if (workResult.isFailure) {
      workResult.failure.throwError();
    }
  }
}
