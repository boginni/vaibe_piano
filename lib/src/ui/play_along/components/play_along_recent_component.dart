import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/recent_song_entity.dart';
import '../../app/extensions/context_extensions.dart';

class PlayAlongRecentComponent extends StatelessWidget {
  const PlayAlongRecentComponent({
    super.key,
    required this.recent,
    required this.onOpenFile,
    required this.onOpen,
    required this.onForget,
    required this.preview,
  });

  final List<RecentSongEntity> recent;
  final VoidCallback onOpenFile;
  final ValueChanged<String> onOpen;
  final ValueChanged<String> onForget;
  final Widget Function(RecentSongEntity song) preview;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                l10n.recent_songs,
                style: context.textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: FilledButton.tonalIcon(
                onPressed: () {
                  Navigator.of(context).pop();

                  onOpenFile();
                },
                icon: const Icon(Icons.folder_open_outlined),
                label: Text(l10n.open_a_song),
              ),
            ),
            const SizedBox(height: 8),
            const Divider(),
            if (recent.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.the_songs_you_open_show_up_here,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            Expanded(
              child: ListView(
                children: [
                  for (final song in recent) ...[
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.music_note_outlined),
                      title: Text(song.title, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        song.folder,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        Navigator.of(context).pop();

                        onOpen(song.path);
                      },
                      trailing: IconButton(
                        tooltip: l10n.forget_this_song,
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () => onForget(song.path),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 48, right: 16),
                      child: preview(song),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
