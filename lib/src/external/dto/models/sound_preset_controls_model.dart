import '../../../domain/dto/entities/sound/sound_control_enum.dart';

class SoundPresetControlsModel {
  const SoundPresetControlsModel(this.controls);

  factory SoundPresetControlsModel.withEveryControl(
    Map<SoundControlEnum, double> changes,
  ) => SoundPresetControlsModel({
    for (final control in SoundControlEnum.values)
      control: changes[control] ?? control.initial,
  });

  factory SoundPresetControlsModel.fromJson(Map<String, dynamic> json) =>
      SoundPresetControlsModel.withEveryControl({
        for (final control in SoundControlEnum.values)
          if (json[control.name] case final num value)
            control: value.toDouble(),
      });

  final Map<SoundControlEnum, double> controls;

  Map<String, double> toJson() => {
    for (final MapEntry(:key, :value) in controls.entries) key.name: value,
  };
}
