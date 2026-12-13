import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';
import 'microphone_pitch_rule_component.dart';

class MicrophonePitchNotesComponent extends StatelessWidget {
  const MicrophonePitchNotesComponent({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final PitchSettingsEntity settings;
  final ValueChanged<PitchSettingsEntity> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MicrophonePitchRuleComponent(
          label: l10n.notes_at_once,
          value: '${settings.maxNotes}',
          explanation: l10n
              .more_than_one_finds_chords_and_double_stops_from_the_notes_partials_the_rules_below_are_for_one_note,
          slider: Slider(
            value: settings.maxNotes.toDouble(),
            min: 1,
            max: 6,
            divisions: 5,
            onChanged: (v) => onChanged(settings.copyWith(maxNotes: v.round())),
          ),
        ),
        if (settings.several)
          MicrophonePitchRuleComponent(
            label: l10n.weakest_note,
            value: l10n.x_percent((settings.minStrength * 100).round()),
            explanation: l10n
                .a_note_weaker_than_this_share_of_the_strongest_isnt_heard_lower_finds_quiet_notes_and_ghosts,
            slider: Slider(
              value: settings.minStrength,
              min: 0.1,
              max: 0.9,
              divisions: 16,
              onChanged: (v) => onChanged(settings.copyWith(minStrength: v)),
            ),
          ),
      ],
    );
  }
}
