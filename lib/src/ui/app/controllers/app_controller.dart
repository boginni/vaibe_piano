import '../../../domain/repositories/metronome_repository.dart';
import '../../../domain/repositories/midi_input_repository.dart';
import '../../../domain/repositories/piano_repository.dart';
import '../../../domain/repositories/sound_repository.dart';
import '../app_routes.dart';

class AppController {
  const AppController(
    this.pianoRepository,
    this.midiInputRepository,
    this.metronomeRepository,
    this.soundRepository, {
    required this.appRoutes,
  });

  final PianoRepository pianoRepository;
  final MidiInputRepository midiInputRepository;
  final MetronomeRepository metronomeRepository;
  final SoundRepository soundRepository;
  final AppRoutes appRoutes;

  // The app is closing: nothing is left to show a failure.
  Future<void> close() async {
    metronomeRepository.stop();
    midiInputRepository.stopWatching();
    pianoRepository.releaseAll();
    await soundRepository.stop();
  }
}
