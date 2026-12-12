import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/selection_export_enum.dart';
import '../../../domain/dto/entities/play_along/song_entity.dart';
import '../../app/extensions/context_extensions.dart';
import 'play_along_loop_component.dart';

class PlayAlongTransportComponent extends StatelessWidget {
  const PlayAlongTransportComponent({
    super.key,
    required this.song,
    required this.showTitle,
    required this.showLoop,
    required this.finished,
    required this.listening,
    required this.metronomeFollows,
    required this.loopStart,
    required this.loopEnd,
    required this.onListen,
    required this.onMetronome,
    required this.onLoopStart,
    required this.onLoopEnd,
    required this.onClearLoop,
    required this.onExport,
    required this.onStartOver,
    required this.onClose,
  });

  final SongEntity song;
  final bool showTitle;
  final bool showLoop;
  final bool finished;
  final bool listening;
  final bool metronomeFollows;
  final double? loopStart;
  final double? loopEnd;
  final VoidCallback onListen;
  final VoidCallback onMetronome;
  final VoidCallback onLoopStart;
  final VoidCallback onLoopEnd;
  final VoidCallback onClearLoop;
  final ValueChanged<SelectionExportEnum> onExport;
  final VoidCallback onStartOver;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (showTitle) ...[
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 280),
                    child: Text(
                      song.title,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
                Tooltip(
                  message: l10n.hear_the_song_from_the_cursor,
                  child: FilledButton.tonalIcon(
                    onPressed: onListen,
                    icon: Icon(listening ? Icons.stop : Icons.headphones),
                    label: Text(listening ? l10n.stop : l10n.playback),
                  ),
                ),
                const SizedBox(width: 12),
                FilterChip(
                  avatar: const Icon(Icons.av_timer),
                  label: Text(l10n.metronome),
                  tooltip: l10n.click_on_the_songs_beats,
                  selected: metronomeFollows,
                  onSelected: (_) => onMetronome(),
                ),
                if (showLoop) ...[
                  const SizedBox(width: 12),
                  PlayAlongLoopComponent(
                    loopStart: loopStart,
                    loopEnd: loopEnd,
                    beatsPerBar: song.score.beatsPerBar,
                    onStart: onLoopStart,
                    onEnd: onLoopEnd,
                    onClear: onClearLoop,
                    onExport: onExport,
                  ),
                ],
              ],
            ),
          ),
        ),
        if (finished)
          Text(
            l10n.you_played_it_all,
            style: context.textTheme.titleMedium?.copyWith(
              color: context.colorScheme.primary,
            ),
          ),
        IconButton(
          tooltip: l10n.start_over,
          onPressed: onStartOver,
          icon: const Icon(Icons.replay),
        ),
        IconButton(
          tooltip: l10n.close_the_song,
          onPressed: onClose,
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}
