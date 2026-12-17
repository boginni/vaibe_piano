import '../../../domain/dto/entities/sound/sound_control_enum.dart';

class SoundPresetControlsModel {
  const SoundPresetControlsModel(this.controls);

  factory SoundPresetControlsModel.withEveryControl(
    Map<SoundControlEnum, double> changes,
  ) => SoundPresetControlsModel({
    for (final control in SoundControlEnum.values)
      control: changes[control] ?? control.initial,
  });

  factory SoundPresetControlsModel.fromJson(Map<String, dynamic> json) {
    final savedControls = SoundControlEnum.values.where(
      (control) => json[control.name] is num,
    );

    return SoundPresetControlsModel.withEveryControl({
      for (final control in savedControls)
        control: (json[control.name] as num).toDouble(),
    });
  }

  final Map<SoundControlEnum, double> controls;

  Map<String, double> toJson() => {
    for (final controlSetting in controls.entries)
      controlSetting.key.name: controlSetting.value,
  };
}
