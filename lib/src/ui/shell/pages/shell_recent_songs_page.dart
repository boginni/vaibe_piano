import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:media_playback_components/media_playback_components.dart';

import '../../app/extensions/picker_texts_extensions.dart';
import '../../play_along/components/play_along_recent_component.dart';
import '../controllers/shell_controller.dart';

class ShellRecentSongsPage extends StatelessWidget {
  const ShellRecentSongsPage({
    super.key,
    required this.controller,
  });

  final ShellController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final playAlong = controller.playAlongController;

    return ValueListenableBuilder(
      valueListenable: playAlong.recentStore,
      builder: (context, recentSongs, child) {
        return PlayAlongRecentComponent(
          recent: recentSongs,
          onOpenFile: () =>
              controller.songController.openSong(label: l10n.scores),
          onOpen: controller.songController.openRecentSong,
          onForget: playAlong.forget,
          preview: (song) {
            return MediaPreviewView(
              media: MediaEntity.ofPath(song.path),
              controller: controller.previewPlayer,
              texts: context.mediaPreviewTexts,
            );
          },
        );
      },
    );
  }
}
