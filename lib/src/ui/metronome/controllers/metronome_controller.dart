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
