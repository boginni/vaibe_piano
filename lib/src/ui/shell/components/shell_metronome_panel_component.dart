import 'package:flutter/material.dart';

import '../../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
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
    required this.onBeatsPerBarChanged,
    required this.onTickSoundChanged,
    required this.onVolumeChanged,
  });

  final ShellStore shellStore;
  final MetronomeStore metronomeStore;
  final VoidCallback onRunningToggled;
  final ValueChanged<int> onBpmChanged;
  final ValueChanged<int> onBeatsPerBarChanged;
  final ValueChanged<MetronomeTickSoundEnum> onTickSoundChanged;
  final ValueChanged<double> onVolumeChanged;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: shellStore,
    builder: (context, child) => AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: !shellStore.metronomeOpen
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: ListenableBuilder(
                listenable: metronomeStore,
                builder: (context, child) => MetronomeComponent(
                  settings: metronomeStore.settings,
                  running: metronomeStore.running,
                  currentBeat: metronomeStore.currentBeat,
                  onRunningToggled: onRunningToggled,
                  onBpmChanged: onBpmChanged,
                  onBeatsPerBarChanged: onBeatsPerBarChanged,
                  onTickSoundChanged: onTickSoundChanged,
                  onVolumeChanged: onVolumeChanged,
                ),
              ),
            ),
    ),
  );
}
