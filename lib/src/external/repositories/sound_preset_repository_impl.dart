import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/sound_control_enum.dart';
import '../../domain/dto/entities/built_in_sound_preset_enum.dart';
import '../../domain/dto/entities/sound_preset_entity.dart';
import '../../domain/failures/sound_preset_failure.dart';
import '../../domain/repositories/sound_preset_repository.dart';
import '../datasources/sound_presets_datasource.dart';

class SoundPresetRepositoryImpl implements SoundPresetRepository {
  const SoundPresetRepositoryImpl(this.datasource);

  final SoundPresetsDatasource datasource;

  static Map<SoundControlEnum, double> _with(
    Map<SoundControlEnum, double> changes,
  ) => {
    for (final control in SoundControlEnum.values)
      control: changes[control] ?? control.initial,
  };

  static final builtIn = [
    // Every control as it starts: the sound as recorded.
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.piano,
      controls: _with({}),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.concertHall,
      controls: _with({SoundControlEnum.reverb: 0.45}),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.cathedralOrgan,
      controls: _with({
        SoundControlEnum.reverb: 1.7,
        SoundControlEnum.resonance: 0.3,
        SoundControlEnum.chorus: 0.15,
        SoundControlEnum.attack: 0.1,
      }),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.softPad,
      controls: _with({
        SoundControlEnum.cutoff: 0.7,
        SoundControlEnum.attack: 0.6,
        SoundControlEnum.chorus: 0.5,
        SoundControlEnum.reverb: 0.8,
        SoundControlEnum.modulation: 0.2,
      }),
    ),
  ];

  @override
  Future<Result<List<SoundPresetEntity>>> list() async {
    try {
      final saved = await datasource.read();
      final names = saved.keys.toList()..sort();
      return Result.success([
        ...builtIn,
        for (final name in names)
          SoundPresetEntity(
            name: name,
            controls: _with({
              for (final control in SoundControlEnum.values)
                if ((saved[name] as Map<String, dynamic>)[control.name]
                    case final num value)
                  control: value.toDouble(),
            }),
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
        name: {
          for (final MapEntry(:key, :value) in controls.entries)
            key.name: value,
        },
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
}
