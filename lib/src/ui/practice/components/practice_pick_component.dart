import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';
import '../../play_along/controllers/play_along_store.dart';

/// What to practise: there with a song or a level open too, to change it.
class PracticePickComponent extends StatelessWidget {
  const PracticePickComponent({
    super.key,
    required this.songStore,
    required this.onOpenSong,
    required this.onOpenLevels,
  });

  final PlayAlongStore songStore;
  final VoidCallback onOpenSong;
  final VoidCallback onOpenLevels;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: ListenableBuilder(
        listenable: songStore,
        builder: (context, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: onOpenLevels,
                      icon: const Icon(Icons.emoji_events_outlined),
                      label: Text(l10n.pick_a_level),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onOpenSong,
                      icon: const Icon(Icons.library_music_outlined),
                      label: Text(l10n.pick_a_song),
                    ),
                  ),
                ],
              ),
              if (songStore.state is! PlayAlongStoreSuccessState)
                Text(
                  l10n.open_a_song_or_a_level_to_practise,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
