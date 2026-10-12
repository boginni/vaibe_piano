import 'package:flutter/material.dart';

import '../../domain/entities/metronome_sound.dart';
import '../controllers/metronome_controller.dart';

/// Metronome transport, tempo, time signature and sound selection.
class MetronomeBar extends StatelessWidget {
  const MetronomeBar({super.key, required this.controller});

  final MetronomeController controller;

  static String _soundName(MetronomeSound sound) => switch (sound) {
    .click => 'Click',
    .woodblock => 'Woodblock',
    .cowbell => 'Cowbell',
    .hiHat => 'Hi-hat',
    .drumKit => 'Drum kit',
  };

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final running = controller.isRunning;

        return Wrap(
          spacing: 16,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            IconButton.filledTonal(
              tooltip: running ? 'Stop metronome (M)' : 'Start metronome (M)',
              icon: Icon(running ? Icons.stop : Icons.play_arrow),
              onPressed: controller.toggle,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Slower',
                  icon: const Icon(Icons.remove),
                  onPressed: () => controller.setBpm(controller.bpm - 1),
                ),
                SizedBox(
                  width: 72,
                  child: Text(
                    '${controller.bpm} BPM',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Faster',
                  icon: const Icon(Icons.add),
                  onPressed: () => controller.setBpm(controller.bpm + 1),
                ),
                SizedBox(
                  width: 200,
                  child: Slider(
                    min: MetronomeController.minBpm.toDouble(),
                    max: MetronomeController.maxBpm.toDouble(),
                    value: controller.bpm.toDouble(),
                    onChanged: (value) => controller.setBpm(value.round()),
                  ),
                ),
              ],
            ),
            DropdownButton<int>(
              value: controller.beatsPerBar,
              underline: const SizedBox.shrink(),
              focusColor: Colors.transparent,
              items: [
                for (final beats in MetronomeController.beatsPerBarOptions)
                  DropdownMenuItem(value: beats, child: Text('$beats/4')),
              ],
              onChanged: (beats) {
                if (beats != null) controller.setBeatsPerBar(beats);
              },
            ),
            DropdownButton<MetronomeSound>(
              value: controller.sound,
              underline: const SizedBox.shrink(),
              focusColor: Colors.transparent,
              items: [
                for (final sound in MetronomeSound.values)
                  DropdownMenuItem(
                    value: sound,
                    child: Text(_soundName(sound)),
                  ),
              ],
              onChanged: (sound) {
                if (sound != null) controller.setSound(sound);
              },
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.volume_up,
                  size: 20,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                SizedBox(
                  width: 120,
                  child: Slider(
                    value: controller.volume,
                    onChanged: controller.setVolume,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var beat = 0; beat < controller.beatsPerBar; beat++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Icon(
                      Icons.circle,
                      size: beat == 0 ? 14 : 10,
                      color: beat == controller.currentBeat
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
