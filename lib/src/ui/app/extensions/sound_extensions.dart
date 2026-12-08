import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/sound/sound_entity.dart';
import '../../../domain/dto/entities/sound/sound_family_enum.dart';

extension SoundL10n on SoundEntity {
  String label(BuildContext context) =>
      this == SoundEntity.synthPiano ? context.l10n.synth_piano : name;
}

extension SoundFamilyL10n on SoundFamilyEnum {
  String label(BuildContext context) => switch (this) {
    .piano => context.l10n.piano,
    .chromaticPercussion => context.l10n.chromatic_percussion,
    .organ => context.l10n.organ,
    .guitar => context.l10n.guitar,
    .bass => context.l10n.bass,
    .strings => context.l10n.strings,
    .ensemble => context.l10n.ensemble,
    .brass => context.l10n.brass,
    .reed => context.l10n.reed,
    .pipe => context.l10n.pipe,
    .synthLead => context.l10n.synth_lead,
    .synthPad => context.l10n.synth_pad,
    .synthEffects => context.l10n.synth_effects,
    .ethnic => context.l10n.ethnic,
    .percussive => context.l10n.percussive,
    .soundEffects => context.l10n.sound_effects,
    .drumKits => context.l10n.drum_kits,
    .builtIn => context.l10n.built_in,
  };
}
