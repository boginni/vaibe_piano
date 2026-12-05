import '../../../domain/dto/entities/metronome_settings_entity.dart';
import '../../../domain/dto/entities/metronome_sound.dart';
import '../../../domain/repositories/metronome_repository.dart';
import 'metronome_store.dart';

class MetronomeController {
  const MetronomeController(this.repository, {required this.store});

  final MetronomeRepository repository;
  final MetronomeStore store;

  void toggle() => store.state is MetronomeStoreRunningState ? stop() : start();

  void start() {
    final settings = store.state.settings;
    store.state = MetronomeStoreState.running(settings);
    repository.start(
      settings,
      onBeat: (beat) => store.state = MetronomeStoreState.running(
        store.state.settings,
        beat: beat,
      ),
    );
  }

  bool get following => switch (store.state) {
    MetronomeStoreRunningState(:final following) => following,
    _ => false,
  };

  // Clicks on a song's beats instead of its own clock (see clickBetween),
  // at the song's tempo and, when it can show it, its meter.
  void follow({required int bpm, required int beatsPerBar}) {
    repository.stop();
    final settings = store.state.settings;
    store.state = MetronomeStoreState.running(
      settings.copyWith(
        bpm: bpm,
        beatsPerBar:
            MetronomeSettingsEntity.beatsPerBarOptions.contains(beatsPerBar)
            ? beatsPerBar
            : null,
      ),
      following: true,
    );
  }

  // While following: sounds the steps between `from` and `to` quarter notes
  // of the song, bars counted from its start.
  void clickBetween(double from, double to) {
    final state = store.state;
    if (state is! MetronomeStoreRunningState || !state.following) {
      return;
    }
    final settings = state.settings;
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
      store.state = MetronomeStoreState.running(
        settings,
        beat: beat,
        following: true,
      );
    }
  }

  void stop() {
    repository.stop();
    store.state = MetronomeStoreState.stopped(store.state.settings);
  }

  void setBpm(int bpm) => _update(store.state.settings.copyWith(bpm: bpm));

  void setBeatsPerBar(int beatsPerBar) =>
      _update(store.state.settings.copyWith(beatsPerBar: beatsPerBar));

  void setSound(MetronomeSound sound) =>
      _update(store.state.settings.copyWith(sound: sound));

  void setVolume(double volume) =>
      _update(store.state.settings.copyWith(volume: volume));

  void _update(MetronomeSettingsEntity settings) {
    store.state = store.state.withSettings(settings);
    repository.update(settings);
  }
}
