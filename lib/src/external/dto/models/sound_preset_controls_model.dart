import '../../../domain/dto/entities/sound/sound_control_enum.dart';

abstract final class SoundPresetControlsModel {
  static Map<SoundControlEnum, double> withEveryControl(
    Map<SoundControlEnum, double> changes,
  ) => {
    for (final control in SoundControlEnum.values)
      control: changes[control] ?? control.initial,
  };

  static Map<SoundControlEnum, double> fromJson(Map<String, dynamic> json) =>
      withEveryControl({
        for (final control in SoundControlEnum.values)
          if (json[control.name] case final num value)
            control: value.toDouble(),
      });

  static Map<String, double> toJson(Map<SoundControlEnum, double> controls) => {
    for (final MapEntry(:key, :value) in controls.entries) key.name: value,
  };
}
