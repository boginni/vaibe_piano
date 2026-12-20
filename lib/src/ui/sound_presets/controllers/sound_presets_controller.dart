import '../../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../../domain/dto/entities/sound_presets/built_in_sound_preset_enum.dart';
import '../../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
import '../../../domain/repositories/sound_preset_repository.dart';
import 'sound_presets_store.dart';

class SoundPresetsController {
  const SoundPresetsController(this.repository, {required this.store});

  final SoundPresetRepository repository;
  final SoundPresetsStore store;

  Future<void> init() => _listPresets();

  void startNaming() => store.name.clear();

  /// Saves [controls] as a preset, returning its id, or null unnamed.
  Future<String?> save(Map<SoundControlEnum, double> controls) async {
    final name = store.name.text.trim();

    if (name.isEmpty) {
      return null;
    }

    final result = await repository.save(name, controls);

    if (result.isFailure) {
      result.failure.throwError();
    }

    await _listPresets();

    return SoundPresetEntity(name: name, controls: controls).id;
  }

  Future<void> delete(String name) async {
    final result = await repository.delete(name);

    if (result.isFailure) {
      result.failure.throwError();
    }

    await _listPresets();
  }

  Future<void> overwrite(
    SoundPresetEntity preset,
    Map<SoundControlEnum, double> controls,
  ) async {
    final result = switch (preset.builtIn) {
      final builtIn? => await repository.editBuiltIn(builtIn, controls),
      null => await repository.save(preset.name!, controls),
    };

    if (result.isFailure) {
      result.failure.throwError();
    }

    await _listPresets();
  }

  Future<void> restore(BuiltInSoundPresetEnum preset) async {
    final result = await repository.restoreBuiltIn(preset);

    if (result.isFailure) {
      result.failure.throwError();
    }

    await _listPresets();
  }

  Future<void> used(SoundPresetEntity preset) async {
    final result = await repository.used(preset);

    if (result.isFailure) {
      result.failure.throwError();
    }

    await _listPresets();
  }

  Future<void> _listPresets() async {
    final result = await repository.list();

    if (result.isFailure) {
      result.failure.throwError();
    }

    final recentResult = await repository.recent();

    if (recentResult.isFailure) {
      recentResult.failure.throwError();
    }

    final byId = {for (final preset in result.success) preset.id: preset};

    store
      ..presets = result.success
      ..recent = [
        for (final id in recentResult.success) ?byId[id],
      ];
  }
}
