import '../../../domain/repositories/metronome_repository.dart';
import '../../../domain/repositories/midi_input_repository.dart';
import '../../../domain/repositories/synth_repository.dart';
import '../../../domain/repositories/sound_repository.dart';
import '../app_routes.dart';

class AppController {
  const AppController(
    this.synthRepository,
    this.midiInputRepository,
    this.metronomeRepository,
    this.soundRepository, {
    required this.appRoutes,
  });

  final SynthRepository synthRepository;
  final MidiInputRepository midiInputRepository;
  final MetronomeRepository metronomeRepository;
  final SoundRepository soundRepository;
  final AppRoutes appRoutes;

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
