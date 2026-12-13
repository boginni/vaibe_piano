import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:metronome/metronome.dart';

import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../app/extensions/context_extensions.dart';

class MetronomeComponent extends StatelessWidget {
  const MetronomeComponent({
    super.key,
    required this.settings,
    required this.on,
    required this.following,
    required this.hasSong,
    required this.currentBeat,
    required this.onRunningToggled,
    required this.onBpmChanged,
    required this.onVolumeChanged,
    required this.onSync,
    required this.onCountIn,
    required this.onOpenSettings,
  });

  /// As heard: the song's tempo while following it.
  final MetronomeSettingsEntity settings;
  final bool on;
  final bool following;
  final bool hasSong;

  final int? currentBeat;

  final VoidCallback onRunningToggled;
  final ValueChanged<int> onBpmChanged;
  final ValueChanged<double> onVolumeChanged;
  final ValueChanged<bool> onSync;
  final ValueChanged<int> onCountIn;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final colorScheme = context.colorScheme;

    const min = MetronomeSettingsEntity.minBpm;
    const max = MetronomeSettingsEntity.maxBpm;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton.filledTonal(
              tooltip: on ? l10n.stop_metronome_m : l10n.start_metronome_m,
              icon: Icon(on ? Icons.stop : Icons.play_arrow),
              onPressed: onRunningToggled,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.slower,
                  icon: const Icon(Icons.remove),
                  onPressed: following
                      ? null
                      : () => onBpmChanged(settings.bpm - 1),
                ),
                SizedBox(
                  width: 92,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.x_bpm(settings.bpm),
                        style: context.textTheme.titleMedium,
                      ),
                      Text(
                        TempoNameEnum.of(settings.bpm).label,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.faster,
                  icon: const Icon(Icons.add),
                  onPressed: following
                      ? null
                      : () => onBpmChanged(settings.bpm + 1),
                ),
                SizedBox(
                  width: 200,
                  child: Slider(
                    min: min.toDouble(),
                    max: max.toDouble(),
                    value: settings.bpm.clamp(min, max).toDouble(),
                    onChanged: following
                        ? null
                        : (value) => onBpmChanged(value.round()),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Switch(value: settings.syncWithSong, onChanged: onSync),
                Text(l10n.sync_with_the_music),
              ],
            ),
            Tooltip(
              message:
                  l10n.count_in_before_playback_starting_over_and_each_new_try,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  DropdownButton<int>(
                    value: settings.countIn,
                    underline: const SizedBox.shrink(),
                    focusColor: Colors.transparent,
                    items: [
                      for (final beats
                          in MetronomeSettingsEntity.countInOptions)
                        DropdownMenuItem(
                          value: beats,
                          child: Text(
                            beats == 0
                                ? l10n.no_count_in
                                : l10n.x_beats_before_the_start(beats),
                          ),
                        ),
                    ],
                    onChanged: (beats) {
                      if (beats != null) {
                        onCountIn(beats);
                      }
                    },
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.volume_up,
                  size: 20,
                  color: colorScheme.onSurfaceVariant,
                ),
                SizedBox(
                  width: 120,
                  child: Slider(
                    value: settings.volume,
                    onChanged: onVolumeChanged,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < settings.beatsPerBar; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Icon(
                      Icons.circle,
                      size: i == 0 ? 14 : 10,
                      color: i == currentBeat
                          ? colorScheme.primary
                          : colorScheme.outlineVariant,
                    ),
                  ),
              ],
            ),
            IconButton(
              tooltip: l10n.more_metronome_settings,
              icon: const Icon(Icons.tune),
              onPressed: onOpenSettings,
            ),
          ],
        ),
        Text(
          settings.syncWithSong && !hasSong
              ? l10n.it_will_follow_the_next_song_you_open
              : l10n.the_song_sets_the_tempo_and_the_metronome_starts_and_stops_with_it,
          style: context.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
