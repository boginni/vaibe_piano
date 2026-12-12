import 'dart:async';

import 'package:metronome/metronome.dart';

import '../../../domain/dto/entities/metronome/metronome_rhythm_enum.dart';
import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import '../../../domain/repositories/metronome_repository.dart';
import 'metronome_store.dart';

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

  // While it follows the music, stopping it is letting go of the music.
  void toggleRunning() => store.following
      ? setSync(false)
      : store.running
      ? stop()
      : start();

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

  // Counts the beats chosen, at the music's tempo, and completes when it is
  // time to start: at once when none are. False when stopped on the way.
  Future<bool> countIn() async {
    if (store.settings.countIn == 0) {
      return true;
    }
    store.previewing = null;
    final started = await repository.countIn(
      store.atSong,
      onBeat: (beat, left) => store
        ..countingIn = left
        ..currentBeat = beat,
    );
    if (started) {
      store
        ..countingIn = null
        ..currentBeat = null;
      // It took the clock's place: that goes on, from the same beat.
      if (store.running && !store.following) {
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
      _preview(sound, store.settings.copyWith(tickSound: sound));

  void previewRhythm(MetronomeRhythmEnum rhythm) =>
      _preview(rhythm, store.settings.copyWith(rhythm: rhythm));

  // A bar of it, up to the next one's first beat, nothing set. Asked again
  // it stops. There is one clock, so a metronome running goes on after it.
  void _preview(Enum option, MetronomeSettingsEntity settings) {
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
        if (beat == 0 && bars++ > 0) {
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
    store.song = (bpm: bpm, beatsPerBar: beatsPerBar);
    _stopOwnClock();
  }

  void clearSong() {
    store
      ..song = null
      ..currentBeat = null;
  }

  void setSync(bool on) {
    _keep(store.settings.copyWith(syncWithSong: on));
    _stopOwnClock();
    store.currentBeat = null;
  }

  void _stopOwnClock() {
    if (store.following && store.running) {
      stop();
    }
  }

  // The music went from one place to another, in beats.
  void musicMoved(double from, double to) {
    if (!store.following) {
      return;
    }
    final settings = store.heard;
    int? beat;
    for (final tick in MetronomeTick.between(
      settings.tempo,
      from: from,
      to: to,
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

  void setBpm(int bpm) => _update(store.settings.copyWith(bpm: bpm));

  void setBeatsPerBar(int beatsPerBar) =>
      _update(store.settings.copyWith(beatsPerBar: beatsPerBar));

  void setTickSound(MetronomeTickSoundEnum tickSound) =>
      _update(store.settings.copyWith(tickSound: tickSound));

  void setRhythm(MetronomeRhythmEnum rhythm) =>
      _update(store.settings.copyWith(rhythm: rhythm));

  void setAccent(bool accent) =>
      _update(store.settings.copyWith(accent: accent));

  void setVolume(double volume) =>
      _update(store.settings.copyWith(volume: volume));

  void setCountIn(int beats) => _keep(store.settings.copyWith(countIn: beats));

  void _update(MetronomeSettingsEntity settings) {
    stopPreview();
    _keep(settings);
    if (store.running) {
      repository.update(settings);
    }
  }

  void _keep(MetronomeSettingsEntity settings) {
    store.settings = settings;
    unawaited(_save(settings));
  }

  Future<void> _save(MetronomeSettingsEntity settings) async {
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
