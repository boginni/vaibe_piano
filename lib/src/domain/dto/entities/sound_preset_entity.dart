import 'piano_control.dart';

// The presets that come with the app; their names come from the app's
// language.
enum BuiltInSoundPreset { piano, concertHall, cathedralOrgan, softPad }

// A setting of every sound control, built in or saved under a name.
class SoundPresetEntity {
  const SoundPresetEntity({required this.controls, this.builtIn, this.name})
    : assert(
        (builtIn == null) != (name == null),
        'A preset is either built in or saved under a name',
      );

  final Map<PianoControl, double> controls;
  final BuiltInSoundPreset? builtIn;
  final String? name;
}
