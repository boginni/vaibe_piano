import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';

class MetronomeClicksPerBeatComponent extends StatelessWidget {
  const MetronomeClicksPerBeatComponent({
    super.key,
    required this.clicksPerSongBeat,
    required this.enabled,
    required this.onClicksPerSongBeat,
  });

  final int clicksPerSongBeat;

  /// Only a song followed has beats to split.
  final bool enabled;
  final ValueChanged<int> onClicksPerSongBeat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Tooltip(
      message: l10n.clicks_for_each_beat_of_the_song,
      child: SegmentedButton<int>(
        showSelectedIcon: false,
        style: const ButtonStyle(visualDensity: VisualDensity.compact),
        segments: [
          for (final clicks in MetronomeSettingsEntity.clicksPerSongBeatOptions)
            ButtonSegment(value: clicks, label: Text(l10n.x_times(clicks))),
        ],
        selected: {clicksPerSongBeat},
        onSelectionChanged: enabled
            ? (selected) => onClicksPerSongBeat(selected.first)
            : null,
      ),
    );
  }
}
