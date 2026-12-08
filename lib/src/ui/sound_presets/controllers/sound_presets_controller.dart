import '../../../domain/dto/entities/sound_control_enum.dart';
import '../../../domain/repositories/sound_preset_repository.dart';
import 'sound_presets_store.dart';

// The list of presets. Applying one is the sound's: SoundController.applyPreset.
class SoundPresetsController {
  const SoundPresetsController(this.repository, {required this.store});

  final SoundPresetRepository repository;
  final SoundPresetsStore store;

  Future<void> init() => _list();

  void startNaming() => store.name.clear();

  // Saves the controls under the name typed; a blank name saves nothing.
  Future<void> save(Map<SoundControlEnum, double> controls) async {
    final name = store.name.text.trim();
    if (name.isEmpty) {
      return;
    }
    final result = await repository.save(name, controls);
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
