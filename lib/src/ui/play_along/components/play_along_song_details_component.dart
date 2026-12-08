import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/song_entity.dart';
import '../../app/extensions/context_extensions.dart';

// What the song is: its length, beats, tempo and key.
class PlayAlongSongDetailsComponent extends StatelessWidget {
  const PlayAlongSongDetailsComponent({super.key, required this.song});

  final SongEntity song;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final score = song.score;
    final minutes = (score.bars * song.timing.barSeconds / 60).ceil();
    return Text(
      [
        l10n.x_bars(score.bars),
        l10n.about_x_min(minutes),
        l10n.x_beats_a_bar(score.beatsPerBar),
        l10n.x_bpm(song.timing.bpm.round()),
        if (score.sharps > 0)
          l10n.x_sharps(score.sharps)
        else if (score.sharps < 0)
          l10n.x_flats(-score.sharps)
        else
          l10n.no_sharps_or_flats,
      ].join(' · '),
      style: context.textTheme.bodyMedium?.copyWith(
        color: context.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
