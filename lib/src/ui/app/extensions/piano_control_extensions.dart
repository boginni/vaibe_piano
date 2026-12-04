import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/piano_control.dart';

extension PianoControlL10n on PianoControl {
  String label(BuildContext context, double value) => switch (this) {
    .volume => context.l10n.volume_x(
      (PianoControl.volumeGain(value) * 100).round(),
    ),
    .cutoff => context.l10n.cutoff,
    .resonance => context.l10n.resonance,
    .attack => context.l10n.attack,
    .chorus => context.l10n.chorus,
    .delay => context.l10n.delay,
    .reverb => context.l10n.reverb,
    .modulation => context.l10n.modulation,
  };
}
