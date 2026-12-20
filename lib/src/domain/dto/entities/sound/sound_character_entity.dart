import 'sound_control_enum.dart';
import 'sound_family_enum.dart';

class SoundCharacterEntity {
  const SoundCharacterEntity({
    this.controls = const {},
    this.family = SoundFamilyEnum.builtIn,
  });

  final Map<SoundControlEnum, double> controls;
  final SoundFamilyEnum family;

  double of(SoundControlEnum control) => controls[control] ?? control.initial;

  /// The channel's [SoundControlEnum.reverb], from 0 to 2.
  double get reverb => of(SoundControlEnum.reverb);

  /// The channel's [SoundControlEnum.resonance], from 0 to 2.
  double get resonance => of(SoundControlEnum.resonance);

  /// The channel's [SoundControlEnum.cutoff], from 0 to 1.
  double get brightness => of(SoundControlEnum.cutoff);

  /// The [SoundControlEnum.chorus] or modulation, whichever is more, 0 to 1.
  double get wobble {
    final chorus = of(SoundControlEnum.chorus);
    final modulation = of(SoundControlEnum.modulation);

    return chorus > modulation ? chorus : modulation;
  }

  /// The share, 0 to 1, a held note of [family] stays loud.
  double get sustain => switch (family) {
    SoundFamilyEnum.organ ||
    SoundFamilyEnum.strings ||
    SoundFamilyEnum.ensemble ||
    SoundFamilyEnum.brass ||
    SoundFamilyEnum.reed ||
    SoundFamilyEnum.pipe ||
    SoundFamilyEnum.synthLead ||
    SoundFamilyEnum.synthPad => 1,
    SoundFamilyEnum.synthEffects ||
    SoundFamilyEnum.soundEffects ||
    SoundFamilyEnum.ethnic ||
    SoundFamilyEnum.bank => 0.6,
    SoundFamilyEnum.piano ||
    SoundFamilyEnum.builtIn ||
    SoundFamilyEnum.chromaticPercussion ||
    SoundFamilyEnum.guitar ||
    SoundFamilyEnum.bass => 0.35,
    SoundFamilyEnum.percussive || SoundFamilyEnum.drumKits => 0,
  };

  /// The seconds a note's effect lasts after release, by [SoundControlEnum.release].
  double get afterRelease {
    final seconds =
        (0.35 + 0.5 * sustain) * (0.4 + 0.6 * of(SoundControlEnum.release)) +
        0.9 * reverb;

    return seconds.clamp(0.25, 3.5);
  }
}
