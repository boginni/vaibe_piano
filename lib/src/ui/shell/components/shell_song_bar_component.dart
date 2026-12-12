import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/play_along/selection_export_enum.dart';
import '../../app/extensions/context_extensions.dart';
import '../../metronome/controllers/metronome_store.dart';
import '../../play_along/components/play_along_transport_component.dart';
import '../../play_along/controllers/play_along_store.dart';
import '../controllers/shell_store.dart';

class ShellSongBarComponent extends StatelessWidget {
  const ShellSongBarComponent({
    super.key,
    required this.songStore,
    required this.shellStore,
    required this.metronomeStore,
    required this.onOpenSong,
    required this.onOpenLevels,
    required this.onTogglePlaybackPanel,
    required this.onListen,
    required this.onMetronomeSync,
    required this.onLoopStart,
    required this.onLoopEnd,
    required this.onClearLoop,
    required this.onExport,
    required this.onStartOver,
    required this.onCloseSong,
    required this.onToggleViewPanel,
    required this.onToggleSheetPanel,
    required this.onToggleMetronome,
    required this.onOpenSettings,
    required this.onTogglePracticePanel,
  });

  final PlayAlongStore songStore;
  final ShellStore shellStore;
  final MetronomeStore metronomeStore;
  final VoidCallback onOpenSong;
  final VoidCallback onOpenLevels;
  final VoidCallback onTogglePlaybackPanel;
  final VoidCallback onListen;
  final VoidCallback onMetronomeSync;
  final VoidCallback onLoopStart;
  final VoidCallback onLoopEnd;
  final VoidCallback onClearLoop;
  final Future<void> Function(SelectionExportEnum export) onExport;
  final VoidCallback onStartOver;
  final VoidCallback onCloseSong;
  final VoidCallback onToggleViewPanel;
  final VoidCallback onToggleSheetPanel;
  final VoidCallback onToggleMetronome;
  final VoidCallback onOpenSettings;
  final VoidCallback onTogglePracticePanel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: ListenableBuilder(
        listenable: Listenable.merge([songStore, shellStore, metronomeStore]),
        builder: (context, child) {
          final hasSong = songStore.state is PlayAlongStoreReadyState;
          return Row(
            children: [
              IconButton(
                tooltip: l10n.recent_songs,
                onPressed: Scaffold.of(context).openDrawer,
                icon: const Icon(Icons.history),
              ),
              IconButton(
                tooltip: l10n.open_a_song,
                onPressed: onOpenSong,
                icon: const Icon(Icons.library_music_outlined),
              ),
              IconButton(
                tooltip: l10n.levels,
                onPressed: onOpenLevels,
                icon: const Icon(Icons.emoji_events_outlined),
              ),
              if (hasSong)
                IconButton(
                  tooltip: l10n.playback,
                  isSelected: shellStore.playbackPanelOpen,
                  onPressed: onTogglePlaybackPanel,
                  icon: const Icon(Icons.queue_music_outlined),
                  selectedIcon: const Icon(Icons.queue_music),
                ),
              const SizedBox(width: 8),
              Expanded(
                child: switch (songStore.state) {
                  PlayAlongStoreReadyState(:final song, :final listening) &&
                      final state =>
                    PlayAlongTransportComponent(
                      song: song,
                      showTitle: !shellStore.playbackPanelOpen,
                      showLoop: state.level == null,
                      finished: state.finished,
                      listening: listening,
                      metronomeFollows: metronomeStore.followingSong,
                      loopStart: state.loopStart,
                      loopEnd: state.loopEnd,
                      onListen: onListen,
                      onMetronome: onMetronomeSync,
                      onLoopStart: onLoopStart,
                      onLoopEnd: onLoopEnd,
                      onClearLoop: onClearLoop,
                      onExport: (export) async {
                        final copied = l10n.copied_paste_it_where_you_like;
                        final messenger = ScaffoldMessenger.of(context);
                        await onExport(export);
                        messenger.showSnackBar(SnackBar(content: Text(copied)));
                      },
                      onStartOver: onStartOver,
                      onClose: onCloseSong,
                    ),
                  _ => Text(
                    l10n.no_song_open,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                },
              ),
              IconButton(
                tooltip: l10n.view,
                isSelected: shellStore.viewPanelOpen,
                onPressed: onToggleViewPanel,
                icon: const Icon(Icons.visibility_outlined),
                selectedIcon: const Icon(Icons.visibility),
              ),
              if (hasSong)
                IconButton(
                  tooltip: l10n.sheet,
                  isSelected: shellStore.sheetPanelOpen,
                  onPressed: onToggleSheetPanel,
                  icon: const Icon(Icons.article_outlined),
                  selectedIcon: const Icon(Icons.article),
                ),
              IconButton(
                tooltip: l10n.metronome,
                isSelected: shellStore.metronomeOpen,
                onPressed: onToggleMetronome,
                icon: Badge(
                  isLabelVisible: metronomeStore.running,
                  smallSize: 8,
                  child: const Icon(Icons.av_timer),
                ),
              ),
              IconButton(
                tooltip: l10n.settings,
                onPressed: onOpenSettings,
                icon: const Icon(Icons.settings_outlined),
              ),
              IconButton(
                tooltip: l10n.practice,
                isSelected: shellStore.practicePanelOpen,
                onPressed: onTogglePracticePanel,
                icon: const Icon(Icons.piano_outlined),
                selectedIcon: const Icon(Icons.piano),
              ),
            ],
          );
        },
      ),
    );
  }
}
