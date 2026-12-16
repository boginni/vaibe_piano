import '../../../domain/repositories/metronome_repository.dart';
import '../../../domain/repositories/midi_input_repository.dart';
import '../../../domain/repositories/synth_repository.dart';
import '../../../domain/repositories/sound_repository.dart';
import '../../settings/controllers/settings_controller.dart';
import '../app_routes.dart';
import 'app_store.dart';

class AppController {
  const AppController(
    this.synthRepository,
    this.midiInputRepository,
    this.metronomeRepository,
    this.soundRepository, {
    required this.appRoutes,
    required this.store,
    required this.settingsController,
  });

  final SynthRepository synthRepository;
  final MidiInputRepository midiInputRepository;
  final MetronomeRepository metronomeRepository;
  final SoundRepository soundRepository;
  final AppRoutes appRoutes;
  final AppStore store;
  final SettingsController settingsController;

  void setDontAskAgain(bool on) {
    store.dontAskAgain = on;
  }

  /// Quitting with "Don't ask again" ticked: the next close quits at once.
  Future<void> quitConfirmed() async {
    if (store.dontAskAgain) {
      await settingsController.setKeepOpen(false);
    }
  }

  Future<void> close() async {
    metronomeRepository.stop();
    midiInputRepository.stopWatching();
    synthRepository.releaseAll();

    final stopResult = soundRepository.stop();

    if (stopResult.isFailure) {
      stopResult.failure.throwError();
    }
  }
}
