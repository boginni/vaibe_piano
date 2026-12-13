import '../../domain/dto/entities/sound/sound_control_enum.dart';
import '../../domain/dto/entities/sound_presets/built_in_sound_preset_enum.dart';
import '../../domain/dto/entities/sound_presets/sound_preset_entity.dart';
import '../dto/models/sound_preset_controls_model.dart';

class BuiltInSoundPresetsDatasource {
  const BuiltInSoundPresetsDatasource();

  Future<List<SoundPresetEntity>> read() async => [
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.piano,
      controls: SoundPresetControlsModel.withEveryControl({}),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.concertHall,
      controls: SoundPresetControlsModel.withEveryControl({
        SoundControlEnum.reverb: 0.45,
      }),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.harpsichord,
      controls: SoundPresetControlsModel.withEveryControl({
        SoundControlEnum.velocity: 0.15,
        SoundControlEnum.release: 0.7,
        SoundControlEnum.cutoff: 0.9,
        SoundControlEnum.reverb: 0.3,
      }),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.cathedralOrgan,
      controls: SoundPresetControlsModel.withEveryControl({
        SoundControlEnum.velocity: 0,
        SoundControlEnum.release: 0.5,
        SoundControlEnum.attack: 0.1,
        SoundControlEnum.reverb: 1,
      }),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.baroqueOrgan,
      controls: SoundPresetControlsModel.withEveryControl({
        SoundControlEnum.velocity: 0,
        SoundControlEnum.release: 0.3,
        SoundControlEnum.attack: 0.08,
        SoundControlEnum.reverb: 0.45,
      }),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.theatreOrgan,
      controls: SoundPresetControlsModel.withEveryControl({
        SoundControlEnum.velocity: 0,
        SoundControlEnum.release: 0.6,
        SoundControlEnum.chorus: 0.35,
        SoundControlEnum.modulation: 0.3,
        SoundControlEnum.reverb: 0.35,
      }),
    ),
    SoundPresetEntity(
      builtIn: BuiltInSoundPresetEnum.softPad,
      controls: SoundPresetControlsModel.withEveryControl({
        SoundControlEnum.cutoff: 0.7,
        SoundControlEnum.attack: 0.6,
        SoundControlEnum.chorus: 0.5,
        SoundControlEnum.reverb: 0.8,
        SoundControlEnum.modulation: 0.2,
      }),
    ),
  ];
}
