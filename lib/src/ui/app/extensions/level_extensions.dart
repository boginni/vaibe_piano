import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/widgets.dart';

import '../../../domain/dto/entities/levels/level_tier_enum.dart';

extension LevelTierL10n on LevelTierEnum {
  String label(BuildContext context) => switch (this) {
    .beginner => context.l10n.beginner,
    .elementary => context.l10n.elementary,
    .intermediate => context.l10n.intermediate,
    .advanced => context.l10n.advanced,
    .professional => context.l10n.professional,
  };
}
