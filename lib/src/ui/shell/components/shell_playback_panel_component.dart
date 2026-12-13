import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/score_instrument_entity.dart';
import '../../app/extensions/context_extensions.dart';
import '../../play_along/components/play_along_song_details_component.dart';
import '../../play_along/components/play_along_speed_component.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../../play_along/controllers/play_along_view_store.dart';
import '../controllers/shell_store.dart';
import 'shell_panel_section_component.dart';
import 'shell_side_panel_component.dart';

class ShellPlaybackPanelComponent extends StatelessWidget {
  const ShellPlaybackPanelComponent({
    super.key,
    required this.shellStore,
    required this.songStore,
    required this.sheetStore,
    required this.onClose,
    required this.onSpeed,
    required this.instruments,
  });

  final ShellStore shellStore;
  final PlayAlongStore songStore;
  final PlayAlongViewStore sheetStore;
  final VoidCallback onClose;
  final ValueChanged<double> onSpeed;
  final Widget Function(List<ScoreInstrumentEntity> instruments) instruments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ListenableBuilder(
      listenable: Listenable.merge([shellStore, songStore, sheetStore]),
      builder: (context, child) {
        final state = songStore.state;

        if (state is! PlayAlongStoreSuccessState) {
          return const SizedBox.shrink();
        }

        final song = state.song;

        return ShellSidePanelComponent(
          open: shellStore.playbackPanelOpen,
          left: true,
          title: l10n.playback,
          closeTooltip: l10n.close_the_playback_panel,
          onClose: onClose,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(song.title, style: context.textTheme.titleMedium),
                  PlayAlongSongDetailsComponent(song: song),
                  if (state.level == null)
                    PlayAlongSpeedComponent(
                      song: song,
                      speed: sheetStore.state.speed,
                      onSpeed: onSpeed,
                    ),
                ],
              ),
            ),
            if (song.instruments.isNotEmpty) ...[
              const Divider(),
              ShellPanelSectionComponent(
                icon: Icons.queue_music,
                title: l10n.instruments,
                children: [
                  Text(
                    l10n.how_each_instrument_sounds_in_playback_and_accompaniment,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  instruments(song.instruments),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}
