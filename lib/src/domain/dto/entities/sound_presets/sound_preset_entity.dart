import 'built_in_sound_preset_enum.dart';
import '../sound/sound_control_enum.dart';

class SoundPresetEntity {
  const SoundPresetEntity({
    required this.controls,
    this.builtIn,
    this.name,
    this.edited = false,
  }) : assert(
         (builtIn == null) != (name == null),
         'A preset is either built in or saved under a name',
       );

  final Map<SoundControlEnum, double> controls;
  final BuiltInSoundPresetEnum? builtIn;
  final String? name;

  final bool edited;

  // Whether the controls are still the preset's own, unchanged.
  bool matches(Map<SoundControlEnum, double> others) =>
      SoundControlEnum.values.every(
        (c) =>
            ((others[c] ?? c.initial) - (controls[c] ?? c.initial)).abs() <
            1e-6,
      );

  String get id => switch (builtIn) {
    final builtIn? => 'built_in:${builtIn.name}',
    null => 'saved:$name',
  };
}
