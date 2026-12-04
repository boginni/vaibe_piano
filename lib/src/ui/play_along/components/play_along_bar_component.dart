import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/song_entity.dart';
import '../../app/extensions/context_extensions.dart';

class PlayAlongBarComponent extends StatelessWidget {
  const PlayAlongBarComponent({
    super.key,
    required this.song,
    required this.parts,
    required this.finished,
    required this.onTogglePart,
    required this.onStartOver,
    required this.onClose,
  });

  final SongEntity song;
  final Set<String> parts;
  final bool finished;
  final ValueChanged<String> onTogglePart;
  final VoidCallback onStartOver;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Flexible(
          child: Text(
            song.title,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.titleMedium,
          ),
        ),
        const SizedBox(width: 16),
        Text(
          l10n.your_parts,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        for (final part in song.parts)
          if (song.isPitched(part))
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: FilterChip(
                label: Text(song.partName(part)),
                selected: parts.contains(part),
                onSelected: (_) => onTogglePart(part),
              ),
            ),
        const Spacer(),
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
