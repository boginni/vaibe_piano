import 'built_in_sound_preset_enum.dart';
import '../sound/sound_control_enum.dart';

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
