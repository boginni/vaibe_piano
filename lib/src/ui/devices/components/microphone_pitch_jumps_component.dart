import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';
import 'microphone_pitch_rule_component.dart';

class MicrophonePitchJumpsComponent extends StatelessWidget {
  const MicrophonePitchJumpsComponent({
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
          label: l10n.jumps,
          value: off(
            settings.maxJumpCents,
            l10n.x_cents('${settings.maxJumpCents.round()}'),
          ),
          explanation: l10n
              .a_pitch_this_far_from_the_last_counts_only_once_several_readings_agree_on_it,
          slider: Slider(
            value: settings.maxJumpCents,
            max: 1200,
            divisions: 24,
            onChanged: (v) => onChanged(settings.copyWith(maxJumpCents: v)),
          ),
        ),
        MicrophonePitchRuleComponent(
          label: l10n.readings_to_agree,
          value: '${settings.jumpWindows}',
          explanation: l10n.each_reading_is_about_23_ms,
          slider: Slider(
            value: settings.jumpWindows.toDouble(),
            min: 1,
            max: 6,
            divisions: 5,
            onChanged: settings.maxJumpCents <= 0
                ? null
                : (v) => onChanged(settings.copyWith(jumpWindows: v.round())),
          ),
        ),
      ],
    );
  }
}
