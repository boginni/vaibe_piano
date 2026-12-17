import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/pitch_detection_method_enum.dart';
import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';
import 'microphone_pitch_explanation_component.dart';
import 'microphone_pitch_gate_component.dart';
import 'microphone_pitch_jumps_component.dart';
import 'microphone_pitch_notes_component.dart';
import 'microphone_pitch_rule_component.dart';

class MicrophonePitchSettingsComponent extends StatelessWidget {
  const MicrophonePitchSettingsComponent({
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
        MicrophonePitchNotesComponent(settings: settings, onChanged: onChanged),
        const SizedBox(height: 12),
        SegmentedButton<PitchDetectionMethodEnum>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: PitchDetectionMethodEnum.mcleod,
              label: Text(l10n.mcleod),
            ),
            ButtonSegment(
              value: PitchDetectionMethodEnum.autocorrelation,
              label: Text(l10n.autocorrelation),
            ),
          ],
          selected: {settings.method},
          onSelectionChanged: (m) =>
              onChanged(settings.copyWith(method: m.single)),
        ),
        MicrophonePitchExplanationComponent(
          l10n.mcleod_favours_the_note_over_its_harmonics_autocorrelation_is_the_original_method,
        ),
        MicrophonePitchRuleComponent(
          label: l10n.clarity,
          value: off(
            settings.minClarity,
            l10n.x_percent((settings.minClarity * 100).round()),
          ),
          explanation: l10n
              .sounds_less_clearly_a_tone_have_no_pitch_noise_bow_attacks_transitions,
          slider: Slider(
            value: settings.minClarity,
            divisions: 20,
            onChanged: (v) => onChanged(settings.copyWith(minClarity: v)),
          ),
        ),
        MicrophonePitchGateComponent(settings: settings, onChanged: onChanged),
        MicrophonePitchJumpsComponent(settings: settings, onChanged: onChanged),
        MicrophonePitchRuleComponent(
          label: l10n.smoothing,
          value: settings.median <= 1 ? l10n.off : '${settings.median}',
          explanation: l10n
              .the_pitch_is_the_middle_of_this_many_readings_one_wild_reading_vanishes,
          slider: Slider(
            value: settings.median.toDouble(),
            min: 1,
            max: 9,
            divisions: 8,
            onChanged: (v) => onChanged(settings.copyWith(median: v.round())),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: settings == const PitchSettingsEntity()
                ? null
                : () => onChanged(const PitchSettingsEntity()),
            child: Text(l10n.reset_to_defaults),
          ),
        ),
      ],
    );
  }
}
