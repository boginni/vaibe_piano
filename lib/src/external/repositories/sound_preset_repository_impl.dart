import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/piano_control.dart';
import '../../domain/dto/entities/sound_preset_entity.dart';
import '../../domain/failures/sound_preset_failure.dart';
import '../../domain/repositories/sound_preset_repository.dart';
import '../datasources/sound_presets_datasource.dart';

class SoundPresetRepositoryImpl implements SoundPresetRepository {
  const SoundPresetRepositoryImpl(this.datasource);

  final SoundPresetsDatasource datasource;

  static Map<PianoControl, double> _with(Map<PianoControl, double> changes) => {
    for (final control in PianoControl.values)
      control: changes[control] ?? control.initial,
  };

  static final builtIn = [
    // Every control as it starts: the instrument as recorded.
    SoundPresetEntity(builtIn: BuiltInSoundPreset.piano, controls: _with({})),
    SoundPresetEntity(
      builtIn: BuiltInSoundPreset.concertHall,
      controls: _with({PianoControl.reverb: 0.45}),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPreset.cathedralOrgan,
      controls: _with({
        PianoControl.reverb: 1.7,
        PianoControl.resonance: 0.3,
        PianoControl.chorus: 0.15,
        PianoControl.attack: 0.1,
      }),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPreset.softPad,
      controls: _with({
        PianoControl.cutoff: 0.7,
        PianoControl.attack: 0.6,
        PianoControl.chorus: 0.5,
        PianoControl.reverb: 0.8,
        PianoControl.modulation: 0.2,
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
              for (final control in PianoControl.values)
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
    Map<PianoControl, double> controls,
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
