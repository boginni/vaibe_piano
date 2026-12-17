import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../app/extensions/context_extensions.dart';
import 'metronome_beats_component.dart';
import 'metronome_clicks_per_beat_component.dart';
import 'metronome_count_in_component.dart';
import 'metronome_tempo_component.dart';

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
    required this.onClicksPerSongBeat,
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
  final ValueChanged<int> onClicksPerSongBeat;
  final ValueChanged<int> onCountIn;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final colorScheme = context.colorScheme;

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
            MetronomeTempoComponent(
              bpm: settings.bpm,
              following: following,
              onBpmChanged: onBpmChanged,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Switch(value: settings.syncWithSong, onChanged: onSync),
                Text(l10n.sync_with_the_music),
              ],
            ),
            MetronomeClicksPerBeatComponent(
              clicksPerSongBeat: settings.clicksPerSongBeat,
              enabled: settings.syncWithSong,
              onClicksPerSongBeat: onClicksPerSongBeat,
            ),
            MetronomeCountInComponent(
              countIn: settings.countIn,
              onCountIn: onCountIn,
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
            MetronomeBeatsComponent(
              beatsPerBar: settings.beatsPerBar,
              currentBeat: currentBeat,
            ),
            IconButton(
              tooltip: l10n.more_metronome_settings,
              icon: const Icon(Icons.tune),
              onPressed: onOpenSettings,
            ),
          ],
        ),
        Text(
          settings.syncWithSong && hasSong == false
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
