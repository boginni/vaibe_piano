import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/levels/level_entity.dart';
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
    required this.countingIn,
    required this.level,
    required this.onLevel,
    required this.loopStart,
    required this.loopEnd,
    required this.onListen,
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

  final int? countingIn;

  final LevelEntity? level;
  final VoidCallback onLevel;
  final double? loopStart;
  final double? loopEnd;
  final VoidCallback onListen;
  final VoidCallback onLoopStart;
  final VoidCallback onLoopEnd;
  final VoidCallback onClearLoop;
  final ValueChanged<SelectionExportEnum> onExport;
  final VoidCallback onStartOver;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final currentLevel = level;

    return Row(
      children: [
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if (currentLevel != null) ...[
                  ActionChip(
                    avatar: const Icon(Icons.emoji_events_outlined),
                    label: Text(l10n.level_x(currentLevel.number)),
                    tooltip: l10n.pick_a_level,
                    onPressed: onLevel,
                  ),
                  const SizedBox(width: 12),
                ],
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
                    icon: switch (countingIn) {
                      final beatsLeft? => SizedBox.square(
                        dimension: 18,
                        child: Center(child: Text('$beatsLeft')),
                      ),
                      null => Icon(
                        listening ? Icons.stop : Icons.headphones,
                      ),
                    },
                    label: Text(
                      listening || countingIn != null
                          ? l10n.stop
                          : l10n.playback,
                    ),
                  ),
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
                if (finished) ...[
                  const SizedBox(width: 12),
                  Text(
                    l10n.you_played_it_all,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.colorScheme.primary,
                    ),
                  ),
                ],
              ],
            ),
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
