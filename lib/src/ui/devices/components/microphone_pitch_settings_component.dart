import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/pitch_detection_method_enum.dart';
import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';
import 'microphone_pitch_explanation_component.dart';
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

    String off(double value, String text) => value <= 0 ? l10n.off : text;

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
