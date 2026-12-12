import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../domain/dto/entities/sound_presets/built_in_sound_preset_enum.dart';
import '../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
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

  static const _mostRecent = 4;

  static final builtIn = [
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.piano,
      controls: _with({}),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.concertHall,
      controls: _with({SoundControlEnum.reverb: 0.45}),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.harpsichord,
      controls: _with({
        SoundControlEnum.velocity: 0.15,
        SoundControlEnum.release: 0.7,
        SoundControlEnum.cutoff: 0.9,
        SoundControlEnum.reverb: 0.3,
      }),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.cathedralOrgan,
      controls: _with({
        SoundControlEnum.velocity: 0,
        SoundControlEnum.release: 0.5,
        SoundControlEnum.attack: 0.1,
        SoundControlEnum.reverb: 1,
      }),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.baroqueOrgan,
      controls: _with({
        SoundControlEnum.velocity: 0,
        SoundControlEnum.release: 0.3,
        SoundControlEnum.attack: 0.08,
        SoundControlEnum.reverb: 0.45,
      }),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.theatreOrgan,
      controls: _with({
        SoundControlEnum.velocity: 0,
        SoundControlEnum.release: 0.6,
        SoundControlEnum.chorus: 0.35,
        SoundControlEnum.modulation: 0.3,
        SoundControlEnum.reverb: 0.35,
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

  static Map<SoundControlEnum, double> _read(Map<String, dynamic> json) =>
      _with({
        for (final control in SoundControlEnum.values)
          if (json[control.name] case final num value)
            control: value.toDouble(),
      });

  static Map<String, double> _write(Map<SoundControlEnum, double> controls) => {
    for (final MapEntry(:key, :value) in controls.entries) key.name: value,
  };

  @override
  Future<Result<List<SoundPresetEntity>>> list() async {
    try {
      final saved = await datasource.read();
      final edited = await datasource.readBuiltIn();
      final names = saved.keys.toList()..sort();
      return Result.success([
        for (final preset in builtIn)
          if (edited[preset.builtIn!.name]
              case final Map<String, dynamic> controls)
            SoundPresetEntity(
              builtIn: preset.builtIn,
              controls: _read(controls),
              edited: true,
            )
          else
            preset,
        for (final name in names)
          SoundPresetEntity(name: name, controls: _read(saved[name])),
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
        name: _write(controls),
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
        preset.name: _write(controls),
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
      final recent = await datasource.readRecent();
      await datasource.writeRecent([
        preset.id,
        ...recent.where((id) => id != preset.id).take(_mostRecent - 1),
      ]);
      return const Result.success();
    } catch (e, s) {
      return Result.failure(SoundPresetFailure(e, s));
    }
  }
}
