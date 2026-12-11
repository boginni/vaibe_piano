import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/pitch_detection_method_enum.dart';
import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';
import '../../app/extensions/context_extensions.dart';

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
    final s = settings;
    String off(double value, String text) => value <= 0 ? l10n.off : text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Rule(
          label: l10n.notes_at_once,
          value: '${s.maxNotes}',
          explanation: l10n
              .more_than_one_finds_chords_and_double_stops_from_the_notes_partials_the_rules_below_are_for_one_note,
          slider: Slider(
            value: s.maxNotes.toDouble(),
            min: 1,
            max: 6,
            divisions: 5,
            onChanged: (v) => onChanged(s.copyWith(maxNotes: v.round())),
          ),
        ),
        if (s.several)
          _Rule(
            label: l10n.weakest_note,
            value: l10n.x_percent((s.minStrength * 100).round()),
            explanation: l10n
                .a_note_weaker_than_this_share_of_the_strongest_isnt_heard_lower_finds_quiet_notes_and_ghosts,
            slider: Slider(
              value: s.minStrength,
              min: 0.1,
              max: 0.9,
              divisions: 16,
              onChanged: (v) => onChanged(s.copyWith(minStrength: v)),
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
          selected: {s.method},
          onSelectionChanged: (m) => onChanged(s.copyWith(method: m.single)),
        ),
        _Explanation(
          l10n.mcleod_favours_the_note_over_its_harmonics_autocorrelation_is_the_original_method,
        ),
        _Rule(
          label: l10n.clarity,
          value: off(
            s.minClarity,
            l10n.x_percent((s.minClarity * 100).round()),
          ),
          explanation: l10n
              .sounds_less_clearly_a_tone_have_no_pitch_noise_bow_attacks_transitions,
          slider: Slider(
            value: s.minClarity,
            divisions: 20,
            onChanged: (v) => onChanged(s.copyWith(minClarity: v)),
          ),
        ),
        _Rule(
          label: l10n.quiet_gate,
          value: off(s.gateDecibels, l10n.x_db(s.gateDecibels.round())),
          explanation: l10n
              .sounds_this_much_quieter_than_the_loudest_lately_have_no_pitch_a_notes_tail_the_room,
          slider: Slider(
            value: s.gateDecibels,
            max: 40,
            divisions: 40,
            onChanged: (v) => onChanged(s.copyWith(gateDecibels: v)),
          ),
        ),
        _Rule(
          label: l10n.lately,
          value: l10n.x_seconds(s.gateSeconds.toStringAsFixed(2)),
          explanation: l10n.how_far_back_the_gate_looks_for_the_loudest,
          slider: Slider(
            value: s.gateSeconds,
            min: 0.25,
            max: 3,
            divisions: 11,
            onChanged: s.gateDecibels <= 0
                ? null
                : (v) => onChanged(s.copyWith(gateSeconds: v)),
          ),
        ),
        _Rule(
          label: l10n.jumps,
          value: off(s.maxJumpCents, l10n.x_cents('${s.maxJumpCents.round()}')),
          explanation: l10n
              .a_pitch_this_far_from_the_last_counts_only_once_several_readings_agree_on_it,
          slider: Slider(
            value: s.maxJumpCents,
            max: 1200,
            divisions: 24,
            onChanged: (v) => onChanged(s.copyWith(maxJumpCents: v)),
          ),
        ),
        _Rule(
          label: l10n.readings_to_agree,
          value: '${s.jumpWindows}',
          explanation: l10n.each_reading_is_about_23_ms,
          slider: Slider(
            value: s.jumpWindows.toDouble(),
            min: 1,
            max: 6,
            divisions: 5,
            onChanged: s.maxJumpCents <= 0
                ? null
                : (v) => onChanged(s.copyWith(jumpWindows: v.round())),
          ),
        ),
        _Rule(
          label: l10n.smoothing,
          value: s.median <= 1 ? l10n.off : '${s.median}',
          explanation: l10n
              .the_pitch_is_the_middle_of_this_many_readings_one_wild_reading_vanishes,
          slider: Slider(
            value: s.median.toDouble(),
            min: 1,
            max: 9,
            divisions: 8,
            onChanged: (v) => onChanged(s.copyWith(median: v.round())),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: s == const PitchSettingsEntity()
                ? null
                : () => onChanged(const PitchSettingsEntity()),
            child: Text(l10n.reset_to_defaults),
          ),
        ),
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({
    required this.label,
    required this.value,
    required this.explanation,
    required this.slider,
  });

  final String label;
  final String value;
  final String explanation;
  final Widget slider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: context.textTheme.labelLarge),
              ),
              Text(value, style: context.textTheme.labelLarge),
            ],
          ),
          _Explanation(explanation),
          SliderTheme(
            data: const SliderThemeData(
              padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            ),
            child: slider,
          ),
        ],
      ),
    );
  }
}

class _Explanation extends StatelessWidget {
  const _Explanation(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
