import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/metronome/metronome_rhythm_enum.dart';
import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/metronome_rhythm_extensions.dart';
import '../../app/extensions/metronome_tick_sound_extensions.dart';
import 'settings_option_list_component.dart';
import 'settings_row_component.dart';

class SettingsMetronomeComponent extends StatelessWidget {
  const SettingsMetronomeComponent({
    super.key,
    required this.settings,
    required this.following,
    required this.onBeatsPerBar,
    required this.onTickSound,
    required this.onRhythm,
    required this.onAccent,
    required this.previewing,
    required this.onPreviewSound,
    required this.onPreviewRhythm,
  });

  final MetronomeSettingsEntity settings;

  /// Whether a song sets its tempo and its bars.
  final bool following;
  final ValueChanged<int> onBeatsPerBar;
  final ValueChanged<MetronomeTickSoundEnum> onTickSound;
  final ValueChanged<MetronomeRhythmEnum> onRhythm;
  final ValueChanged<bool> onAccent;

  /// The sound or the rhythm being heard, null for none.
  final Enum? previewing;
  final ValueChanged<MetronomeTickSoundEnum> onPreviewSound;
  final ValueChanged<MetronomeRhythmEnum> onPreviewRhythm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        SettingsRowComponent(
          title: l10n.beats_per_bar,
          explanation: l10n.while_synced_the_song_sets_the_beats_of_the_bar,
          child: DropdownButton<int>(
            value: settings.beatsPerBar,
            underline: const SizedBox.shrink(),
            focusColor: Colors.transparent,
            items: [
              for (final beats in {
                ...MetronomeSettingsEntity.beatsPerBarOptions,
                settings.beatsPerBar,
              })
                DropdownMenuItem(value: beats, child: Text('$beats')),
            ],
            onChanged: following ? null : (beats) => onBeatsPerBar(beats!),
          ),
        ),
        SettingsRowComponent(
          title: l10n.accent_the_first_beat,
          explanation: l10n.it_tells_where_each_bar_starts,
          child: Switch(value: settings.accent, onChanged: onAccent),
        ),
        const Divider(),
        SettingsOptionListComponent(
          title: l10n.sound,
          explanation: l10n.hear_a_bar_of_it_before_choosing,
          options: {
            for (final sound in MetronomeTickSoundEnum.values)
              sound: sound.label(context),
          },
          selected: settings.tickSound,
          previewing: previewing,
          onSelect: onTickSound,
          onPreview: onPreviewSound,
        ),
        const Divider(),
        SettingsOptionListComponent(
          title: l10n.rhythm,
          explanation: l10n.what_is_heard_between_the_beats,
          options: {
            for (final rhythm in MetronomeRhythmEnum.values)
              rhythm: rhythm.label(context),
          },
          selected: settings.rhythm,
          previewing: previewing,
          onSelect: onRhythm,
          onPreview: onPreviewRhythm,
        ),
        const Divider(),
        Text(
          l10n.tempo_sync_and_count_in_are_in_the_metronome_panel,
          style: context.textTheme.bodySmall?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
