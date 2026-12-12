import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/metronome/metronome_rhythm_enum.dart';

extension MetronomeRhythmL10n on MetronomeRhythmEnum {
  String label(BuildContext context) => switch (this) {
    .beats => context.l10n.only_the_beats,
    .eighths => context.l10n.eighth_notes,
    .triplets => context.l10n.triplets,
    .swing => context.l10n.swing,
    .sixteenths => context.l10n.sixteenth_notes,
  };
}
