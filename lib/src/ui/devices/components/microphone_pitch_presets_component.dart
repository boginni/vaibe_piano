import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/pitch_preset_enum.dart';
import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';

class MicrophonePitchPresetsComponent extends StatelessWidget {
  const MicrophonePitchPresetsComponent({
    super.key,
    required this.settings,
    required this.onChanged,
  });

  final PitchSettingsEntity settings;
  final ValueChanged<PitchSettingsEntity> onChanged;

  static String _label(BuildContext context, PitchPresetEnum preset) =>
      switch (preset) {
        PitchPresetEnum.oneNote => context.l10n.one_note,
        PitchPresetEnum.violin => context.l10n.violin,
        PitchPresetEnum.doubleStops => context.l10n.double_stops,
        PitchPresetEnum.voice => context.l10n.voice,
        PitchPresetEnum.guitar => context.l10n.guitar,
        PitchPresetEnum.pianoChords => context.l10n.piano_chords,
      };

  @override
  Widget build(BuildContext context) {
    final current = PitchPresetEnum.of(settings);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final preset in PitchPresetEnum.values)
          ChoiceChip(
            label: Text(_label(context, preset)),
            selected: preset == current,
            onSelected: (_) => onChanged(preset.settings),
          ),
        // What the fine tuning makes of it: there is nothing to pick.
        ChoiceChip(
          label: Text(context.l10n.custom),
          selected: current == null,
          onSelected: current == null ? (_) {} : null,
        ),
      ],
    );
  }
}
