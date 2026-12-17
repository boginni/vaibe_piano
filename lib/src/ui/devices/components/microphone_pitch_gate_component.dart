import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';
import 'microphone_pitch_rule_component.dart';

class MicrophonePitchGateComponent extends StatelessWidget {
  const MicrophonePitchGateComponent({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final PitchSettingsEntity settings;
  final ValueChanged<PitchSettingsEntity> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    String off(double setting, String text) => setting <= 0 ? l10n.off : text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MicrophonePitchRuleComponent(
          label: l10n.quiet_gate,
          value: off(
            settings.gateDecibels,
            l10n.x_db(settings.gateDecibels.round()),
          ),
          explanation: l10n
              .sounds_this_much_quieter_than_the_loudest_lately_have_no_pitch_a_notes_tail_the_room,
          slider: Slider(
            value: settings.gateDecibels,
            max: 40,
            divisions: 40,
            onChanged: (v) => onChanged(settings.copyWith(gateDecibels: v)),
          ),
        ),
        MicrophonePitchRuleComponent(
          label: l10n.lately,
          value: l10n.x_seconds(settings.gateSeconds.toStringAsFixed(2)),
          explanation: l10n.how_far_back_the_gate_looks_for_the_loudest,
          slider: Slider(
            value: settings.gateSeconds,
            min: 0.25,
            max: 3,
            divisions: 11,
            onChanged: settings.gateDecibels <= 0
                ? null
                : (v) => onChanged(settings.copyWith(gateSeconds: v)),
          ),
        ),
      ],
    );
  }
}
