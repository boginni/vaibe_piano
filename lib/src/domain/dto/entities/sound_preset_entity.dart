import 'built_in_sound_preset_enum.dart';
import 'sound_control_enum.dart';

// A setting of every sound control, built in or saved under a name.
class SoundPresetEntity {
  const SoundPresetEntity({required this.controls, this.builtIn, this.name})
    : assert(
        (builtIn == null) != (name == null),
        'A preset is either built in or saved under a name',
      );

  final Map<SoundControlEnum, double> controls;
  final BuiltInSoundPresetEnum? builtIn;
  final String? name;
}
