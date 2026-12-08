import 'package:flutter/material.dart';

import '../../../domain/dto/entities/metronome/metronome_sound_enum.dart';
import '../../metronome/components/metronome_component.dart';
import '../../metronome/controllers/metronome_store.dart';
import '../controllers/shell_store.dart';

class ShellMetronomePanelComponent extends StatelessWidget {
  const ShellMetronomePanelComponent({
    super.key,
    required this.shellStore,
    required this.metronomeStore,
    required this.onToggle,
    required this.onBpm,
    required this.onBeatsPerBar,
    required this.onSound,
    required this.onVolume,
  });

  final ShellStore shellStore;
  final MetronomeStore metronomeStore;
  final VoidCallback onToggle;
  final ValueChanged<int> onBpm;
  final ValueChanged<int> onBeatsPerBar;
  final ValueChanged<MetronomeSoundEnum> onSound;
  final ValueChanged<double> onVolume;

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
                  beat: metronomeStore.beat,
                  onToggle: onToggle,
                  onBpm: onBpm,
                  onBeatsPerBar: onBeatsPerBar,
                  onSound: onSound,
                  onVolume: onVolume,
                ),
              ),
            ),
    ),
  );
}
