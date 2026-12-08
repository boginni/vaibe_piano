import '../../../domain/dto/entities/metronome_settings_entity.dart';
import '../../../domain/dto/entities/metronome_sound_enum.dart';
import '../../../domain/repositories/metronome_repository.dart';
import 'metronome_store.dart';

class MetronomeController {
  const MetronomeController(this.repository, {required this.store});

  final MetronomeRepository repository;
  final MetronomeStore store;

  void toggle() => store.running ? stop() : start();

  void start() {
    store
      ..running = true
      ..beat = null
      ..following = false;
    repository.start(store.settings, onBeat: (beat) => store.beat = beat);
  }

  bool get following => store.running && store.following;

  // Clicks on a song's beats instead of its own clock (see clickBetween),
  // at the song's tempo and, when it can show it, its meter.
  void follow({required int bpm, required int beatsPerBar}) {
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
      ..beat = null
      ..following = true;
  }

  // While following: sounds the steps between `from` and `to` quarter notes
  // of the song, bars counted from its start.
  void clickBetween(double from, double to) {
    if (!following) {
      return;
    }
    final settings = store.settings;
    final perBeat = settings.sound.stepsPerBeat;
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
      store.beat = beat;
    }
  }

  void stop() {
    repository.stop();
    store
      ..running = false
      ..beat = null
      ..following = false;
  }

  void setBpm(int bpm) => _update(store.settings.copyWith(bpm: bpm));

  void setBeatsPerBar(int beatsPerBar) =>
      _update(store.settings.copyWith(beatsPerBar: beatsPerBar));

  void setSound(MetronomeSoundEnum sound) =>
      _update(store.settings.copyWith(sound: sound));

  void setVolume(double volume) =>
      _update(store.settings.copyWith(volume: volume));

  void _update(MetronomeSettingsEntity settings) {
    store.settings = settings;
    repository.update(settings);
  }
}
