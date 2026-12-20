import '../../../domain/repositories/metronome_repository.dart';
import '../../../domain/repositories/midi_input_repository.dart';
import '../../../domain/repositories/synth_repository.dart';
import '../../../domain/repositories/sound_repository.dart';
import '../../../domain/repositories/tray_repository.dart';
import '../app_routes.dart';

class AppController {
  const AppController(
    this.synthRepository,
    this.midiInputRepository,
    this.metronomeRepository,
    this.soundRepository,
    this.trayRepository, {
    required this.appRoutes,
  });

  final SynthRepository synthRepository;
  final MidiInputRepository midiInputRepository;
  final MetronomeRepository metronomeRepository;
  final SoundRepository soundRepository;
  final TrayRepository trayRepository;
  final AppRoutes appRoutes;

  Future<bool> hideInsteadOfQuitting() async {
    final hidesResult = await trayRepository.hidesOnExitRequest();

    if (hidesResult.isFailure) {
      hidesResult.failure.throwError();
    }

    if (hidesResult.success == false) {
      return false;
    }

    final hideResult = await trayRepository.hideWindow();

    if (hideResult.isFailure) {
      hideResult.failure.throwError();
    }

    return true;
  }

  Future<void> close() async {
    final metronomeResult = await metronomeRepository.stop();

    if (metronomeResult.isFailure) {
      metronomeResult.failure.throwError();
    }

    final disconnectResult = await midiInputRepository.disconnect();

    if (disconnectResult.isFailure) {
      disconnectResult.failure.throwError();
    }

    final releaseResult = await synthRepository.releaseAll();

    if (releaseResult.isFailure) {
      releaseResult.failure.throwError();
    }

    final stopResult = await soundRepository.stop();

    if (stopResult.isFailure) {
      stopResult.failure.throwError();
    }
  }
}
