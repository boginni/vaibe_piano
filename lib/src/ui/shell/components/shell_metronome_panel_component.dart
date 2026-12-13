import 'package:flutter/material.dart';

import '../../metronome/components/metronome_component.dart';
import '../../metronome/controllers/metronome_store.dart';
import '../controllers/shell_store.dart';

class ShellMetronomePanelComponent extends StatelessWidget {
  const ShellMetronomePanelComponent({
    super.key,
    required this.shellStore,
    required this.metronomeStore,
    required this.onRunningToggled,
    required this.onBpmChanged,
    required this.onVolumeChanged,
    required this.onSync,
    required this.onClicksPerSongBeat,
    required this.onCountIn,
    required this.onOpenSettings,
  });

  final ShellStore shellStore;
  final MetronomeStore metronomeStore;
  final VoidCallback onRunningToggled;
  final ValueChanged<int> onBpmChanged;
  final ValueChanged<double> onVolumeChanged;
  final ValueChanged<bool> onSync;
  final ValueChanged<int> onClicksPerSongBeat;
  final ValueChanged<int> onCountIn;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: shellStore,
      builder: (context, child) {
        return AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: !shellStore.metronomeOpen
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: ListenableBuilder(
                    listenable: metronomeStore,
                    builder: (context, child) {
                      return MetronomeComponent(
                        settings: metronomeStore.heard,
                        on: metronomeStore.on,
                        following: metronomeStore.following,
                        hasSong: metronomeStore.song != null,
                        currentBeat: metronomeStore.currentBeat,
                        onRunningToggled: onRunningToggled,
                        onBpmChanged: onBpmChanged,
                        onVolumeChanged: onVolumeChanged,
                        onSync: onSync,
                        onClicksPerSongBeat: onClicksPerSongBeat,
                        onCountIn: onCountIn,
                        onOpenSettings: onOpenSettings,
                      );
                    },
                  ),
                ),
        );
      },
    );
  }
}
