import 'sound_control_enum.dart';
import 'sound_family_enum.dart';

/// What a channel sounds like at a note's start: its controls and the
/// family of its sound, read by what follows the sound (the note effects).
class SoundCharacterEntity {
  const SoundCharacterEntity({
    this.controls = const {},
    this.family = SoundFamilyEnum.builtIn,
  });

  final Map<SoundControlEnum, double> controls;
  final SoundFamilyEnum family;

  double of(SoundControlEnum control) => controls[control] ?? control.initial;

  /// 0 to 2.
  double get reverb => of(SoundControlEnum.reverb);

  /// 0 to 2.
  double get resonance => of(SoundControlEnum.resonance);

  /// 0 to 1: how bright the filter leaves it.
  double get brightness => of(SoundControlEnum.cutoff);

  /// 0 to 1: the chorus or the modulation, whichever is more.
  double get wobble {
    final chorus = of(SoundControlEnum.chorus);
    final modulation = of(SoundControlEnum.modulation);

    return chorus > modulation ? chorus : modulation;
  }

  /// 0 to 1: how much a held note goes on as loud as it started (an organ, a
  /// violin) rather than dying away (a piano, a drum).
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

  /// How long what follows a note goes on once it is let go, in seconds: a
  /// sustained sound rings on longer, the Release control stretches it, and
  /// the reverb's room adds its tail.
  double get afterRelease {
    final seconds =
        (0.35 + 0.5 * sustain) * (0.4 + 0.6 * of(SoundControlEnum.release)) +
        0.9 * reverb;

    return seconds.clamp(0.25, 3.5);
  }
}
