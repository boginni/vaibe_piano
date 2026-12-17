import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../domain/dto/entities/sound_presets/built_in_sound_preset_enum.dart';
import '../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
import '../../domain/failures/sound_preset_failure.dart';
import '../../domain/repositories/sound_preset_repository.dart';
import '../datasources/built_in_sound_presets_datasource.dart';
import '../datasources/sound_presets_datasource.dart';
import '../dto/models/sound_preset_controls_model.dart';

class SoundPresetRepositoryImpl implements SoundPresetRepository {
  const SoundPresetRepositoryImpl(
    this.datasource,
    this.builtInPresets, {
    this.recentLimit = 4,
  });

  final SoundPresetsDatasource datasource;
  final BuiltInSoundPresetsDatasource builtInPresets;
  final int recentLimit;

  @override
  Future<Result<List<SoundPresetEntity>>> list() async {
    try {
      final savedPresets = await datasource.read();

      final editedPresets = await datasource.readBuiltIn();

      final names = savedPresets.keys.toList()..sort();
      final builtIns = await builtInPresets.read();

      SoundPresetEntity withEdits(SoundPresetEntity preset) {
        final editedControls = editedPresets[preset.builtIn!.name];

        if (editedControls is! Map<String, dynamic>) {
          return preset;
        }

        return SoundPresetEntity(
          builtIn: preset.builtIn,
          controls: SoundPresetControlsModel.fromJson(editedControls).controls,
          edited: true,
        );
      }

      return Result.success([
        for (final preset in builtIns) withEdits(preset),

        for (final name in names)
          SoundPresetEntity(
            name: name,
            controls: SoundPresetControlsModel.fromJson(savedPresets[name])
                .controls,
          ),
      ]);
    } catch (e, s) {
      return Result.failure(SoundPresetFailure(e, s));
    }
  }

  @override
  Future<Result<void>> save(
    String name,
    Map<SoundControlEnum, double> controls,
  ) async {
    try {
      await datasource.write({
        ...await datasource.read(),
        name: SoundPresetControlsModel(controls).toJson(),
      });

      return const Result.success();
    } catch (e, s) {
      return Result.failure(SoundPresetFailure(e, s));
    }
  }

  @override
  Future<Result<void>> delete(String name) async {
    try {
      await datasource.write({...await datasource.read()}..remove(name));
      return const Result.success();
    } catch (e, s) {
      return Result.failure(SoundPresetFailure(e, s));
    }
  }

  @override
  Future<Result<void>> editBuiltIn(
    BuiltInSoundPresetEnum preset,
    Map<SoundControlEnum, double> controls,
  ) async {
    try {
      await datasource.writeBuiltIn({
        ...await datasource.readBuiltIn(),
        preset.name: SoundPresetControlsModel(controls).toJson(),
      });

      return const Result.success();
    } catch (e, s) {
      return Result.failure(SoundPresetFailure(e, s));
    }
  }

  @override
  Future<Result<void>> restoreBuiltIn(BuiltInSoundPresetEnum preset) async {
    try {
      await datasource.writeBuiltIn(
        {...await datasource.readBuiltIn()}..remove(preset.name),
      );
      return const Result.success();
    } catch (e, s) {
      return Result.failure(SoundPresetFailure(e, s));
    }
  }

  @override
  Future<Result<List<String>>> recent() async {
    try {
      return Result.success(await datasource.readRecent());
    } catch (e, s) {
      return Result.failure(SoundPresetFailure(e, s));
    }
  }

  @override
  Future<Result<void>> used(SoundPresetEntity preset) async {
    try {
      final recentIds = await datasource.readRecent();

      await datasource.writeRecent([
        preset.id,
        ...recentIds.where((id) => id != preset.id).take(recentLimit - 1),
      ]);
      return const Result.success();
    } catch (e, s) {
      return Result.failure(SoundPresetFailure(e, s));
    }
  }
}
