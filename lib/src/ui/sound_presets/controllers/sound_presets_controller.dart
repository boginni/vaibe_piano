import '../../../domain/dto/entities/piano_control.dart';
import '../../../domain/repositories/sound_preset_repository.dart';
import 'sound_presets_store.dart';

// The list of presets. Applying one is the piano's: PianoController.applyPreset.
class SoundPresetsController {
  const SoundPresetsController(this.repository, {required this.store});

  final SoundPresetRepository repository;
  final SoundPresetsStore store;

  Future<void> init() => _list();

  Future<void> save(String name, Map<PianoControl, double> controls) async {
    final result = await repository.save(name.trim(), controls);
    if (result.isFailure) {
      result.failure.throwError();
    }
    await _list();
  }

  Future<void> delete(String name) async {
    final result = await repository.delete(name);
    if (result.isFailure) {
      result.failure.throwError();
    }
    await _list();
  }

  Future<void> _list() async {
    final result = await repository.list();
    if (result.isFailure) {
      result.failure.throwError();
    }
    store.presets = result.success;
  }
}
