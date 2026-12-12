import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

class PracticeNoSongComponent extends StatelessWidget {
  const PracticeNoSongComponent({
    super.key,
    required this.onOpenSong,
    required this.onOpenLevels,
  });

  final VoidCallback onOpenSong;
  final VoidCallback onOpenLevels;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            l10n.open_a_song_or_a_level_to_practise,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          FilledButton.tonalIcon(
            onPressed: onOpenLevels,
            icon: const Icon(Icons.emoji_events_outlined),
            label: Text(l10n.levels),
          ),
          OutlinedButton.icon(
            onPressed: onOpenSong,
            icon: const Icon(Icons.library_music_outlined),
            label: Text(l10n.pick_a_song),
          ),
        ],
      ),
    );
  }
}
