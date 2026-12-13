import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import 'settings_row_component.dart';

class SettingsReverbComponent extends StatelessWidget {
  const SettingsReverbComponent({
    super.key,
    required this.added,
    required this.onAdded,
  });

  final bool added;
  final ValueChanged<bool> onAdded;

  @override
  Widget build(BuildContext context) {
    return SettingsRowComponent(
      title: context.l10n.reverb_under_the_note,
      explanation: context
          .l10n
          .each_note_keeps_its_full_strength_and_the_reverb_is_added_under_it_off_the_reverb_takes_part_of_its_place,
      child: Switch(value: added, onChanged: onAdded),
    );
  }
}
