import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import '../../../domain/repositories/metronome_repository.dart';
import 'metronome_store.dart';

class MetronomeController {
  const MetronomeController(this.repository, {required this.store});

  final MetronomeRepository repository;
  final MetronomeStore store;

  void toggleRunning() => store.running ? stop() : start();

  void start() {
    store
      ..running = true
      ..currentBeat = null
      ..followingSong = false;
    repository.start(
      store.settings,
      onBeat: (beat) => store.currentBeat = beat,
    );
  }

  bool get followingSong => store.running && store.followingSong;

  void followSong({required int bpm, required int beatsPerBar}) {
    repository.stop();
    store
      ..settings = store.settings.copyWith(
        bpm: bpm,
        beatsPerBar:
            MetronomeSettingsEntity.beatsPerBarOptions.contains(beatsPerBar)
            ? beatsPerBar
            : null,
      )
      ..running = true
      ..currentBeat = null
      ..followingSong = true;
  }

  void clickStepsBetween(double from, double to) {
    if (!followingSong) {
      return;
    }
    final settings = store.settings;
    final perBeat = settings.tickSound.stepsPerBeat;
    const eps = 1e-9;
    int? beat;
    for (
      var step = (from * perBeat - eps).ceil();
      step < (to * perBeat - eps).ceil();
      step++
    ) {
      final inBar = step % settings.stepsPerBar;
      repository.playStep(settings, inBar);
      if (inBar % perBeat == 0) {
        beat = inBar ~/ perBeat;
      }
    }
    if (beat != null) {
      store.currentBeat = beat;
    }
  }

  void stop() {
    repository.stop();
    store
      ..running = false
      ..currentBeat = null
      ..followingSong = false;
  }

  void setBpm(int bpm) => _update(store.settings.copyWith(bpm: bpm));

  void setBeatsPerBar(int beatsPerBar) =>
      _update(store.settings.copyWith(beatsPerBar: beatsPerBar));

  void setTickSound(MetronomeTickSoundEnum tickSound) =>
      _update(store.settings.copyWith(tickSound: tickSound));

  void setVolume(double volume) =>
      _update(store.settings.copyWith(volume: volume));

  void _update(MetronomeSettingsEntity settings) {
    store.settings = settings;
    repository.update(settings);
  }
}
