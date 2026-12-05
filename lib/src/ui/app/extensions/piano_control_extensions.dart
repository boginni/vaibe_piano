import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/piano_control.dart';

extension PianoControlL10n on PianoControl {
  String label(BuildContext context, double value) => switch (this) {
    .volume => context.l10n.volume_x(
      (PianoControl.volumeGain(value) * 100).round(),
    ),
    .cutoff => context.l10n.cutoff,
    .resonance => context.l10n.x_y_percent(
      context.l10n.resonance,
      (value * 100).round(),
    ),
    .attack => context.l10n.attack,
    .chorus => context.l10n.chorus,
    .delay => context.l10n.delay,
    .reverb => context.l10n.x_y_percent(
      context.l10n.reverb,
      (value * 100).round(),
    ),
    .modulation => context.l10n.modulation,
  };
}
