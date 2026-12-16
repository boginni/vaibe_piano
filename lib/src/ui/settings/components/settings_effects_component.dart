import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/settings/note_effect_pace_enum.dart';
import '../../../domain/dto/entities/settings/note_effect_style_enum.dart';
import '../../../domain/dto/entities/settings/settings_entity.dart';
import '../../app/extensions/context_extensions.dart';
import 'settings_row_component.dart';

class SettingsEffectsComponent extends StatelessWidget {
  const SettingsEffectsComponent({
    super.key,
    required this.settings,
    required this.onEffects,
    required this.onEffectStyle,
    required this.onEffectPace,
  });

  final SettingsEntity settings;
  final ValueChanged<bool> onEffects;
  final ValueChanged<NoteEffectStyleEnum> onEffectStyle;
  final ValueChanged<NoteEffectPaceEnum> onEffectPace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final label = context.textTheme.labelLarge;
    final hint = context.textTheme.bodySmall?.copyWith(
      color: context.colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        SettingsRowComponent(
          title: l10n.effects,
          explanation:
              l10n.light_where_each_note_is_played_and_red_for_a_wrong_one,
          child: Switch(value: settings.effects, onChanged: onEffects),
        ),
        Text(l10n.effect_style, style: label),
        SegmentedButton<NoteEffectStyleEnum>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: NoteEffectStyleEnum.glow,
              icon: const Icon(Icons.blur_on),
              label: Text(l10n.glow),
            ),
            ButtonSegment(
              value: NoteEffectStyleEnum.fire,
              icon: const Icon(Icons.local_fire_department_outlined),
              label: Text(l10n.fire),
            ),
            ButtonSegment(
              value: NoteEffectStyleEnum.cyber,
              icon: const Icon(Icons.memory),
              label: Text(l10n.cyber),
            ),
            ButtonSegment(
              value: NoteEffectStyleEnum.shapes,
              icon: const Icon(Icons.category_outlined),
              label: Text(l10n.shapes),
            ),
          ],
          selected: {settings.effectStyle},
          onSelectionChanged: settings.effects
              ? (s) => onEffectStyle(s.first)
              : null,
        ),
        Text(l10n.effect_pace, style: label),
        SegmentedButton<NoteEffectPaceEnum>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: NoteEffectPaceEnum.together,
              icon: const Icon(Icons.drag_handle),
              label: Text(l10n.every_note_alike),
            ),
            ButtonSegment(
              value: NoteEffectPaceEnum.pitch,
              icon: const Icon(Icons.graphic_eq),
              label: Text(l10n.by_pitch),
            ),
          ],
          selected: {settings.effectPace},
          onSelectionChanged: settings.effects
              ? (s) => onEffectPace(s.first)
              : null,
        ),
        Text(
          l10n.each_follows_the_sound_its_reverb_resonance_and_release_whether_it_holds_or_dies_away_and_the_note_held_and_let_go,
          style: hint,
        ),
      ],
    );
  }
}
