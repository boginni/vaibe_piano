import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/metronome/metronome_sound_enum.dart';

extension MetronomeSoundL10n on MetronomeSoundEnum {
  String label(BuildContext context) => switch (this) {
    .click => context.l10n.click,
    .woodblock => context.l10n.woodblock,
    .cowbell => context.l10n.cowbell,
    .hiHat => context.l10n.hi_hat,
    .drumKit => context.l10n.drum_kit,
  };
}
