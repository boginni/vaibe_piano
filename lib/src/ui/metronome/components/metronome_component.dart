import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/metronome_settings_entity.dart';
import '../../../domain/dto/entities/metronome_sound_enum.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/metronome_sound_extensions.dart';

class MetronomeComponent extends StatelessWidget {
  const MetronomeComponent({
    super.key,
    required this.settings,
    required this.running,
    required this.beat,
    required this.onToggle,
    required this.onBpm,
    required this.onBeatsPerBar,
    required this.onSound,
    required this.onVolume,
  });

  final MetronomeSettingsEntity settings;
  final bool running;

  // The beat of the bar that last sounded, or null while stopped.
  final int? beat;

  final VoidCallback onToggle;
  final ValueChanged<int> onBpm;
  final ValueChanged<int> onBeatsPerBar;
  final ValueChanged<MetronomeSoundEnum> onSound;
  final ValueChanged<double> onVolume;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = context.colorScheme;

    return Wrap(
      spacing: 16,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton.filledTonal(
          tooltip: running ? l10n.stop_metronome_m : l10n.start_metronome_m,
          icon: Icon(running ? Icons.stop : Icons.play_arrow),
          onPressed: onToggle,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l10n.slower,
              icon: const Icon(Icons.remove),
              onPressed: () => onBpm(settings.bpm - 1),
            ),
            SizedBox(
              width: 72,
              child: Text(
                l10n.x_bpm(settings.bpm),
                textAlign: TextAlign.center,
                style: context.textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: l10n.faster,
              icon: const Icon(Icons.add),
              onPressed: () => onBpm(settings.bpm + 1),
            ),
            SizedBox(
              width: 200,
              child: Slider(
                min: MetronomeSettingsEntity.minBpm.toDouble(),
                max: MetronomeSettingsEntity.maxBpm.toDouble(),
                value: settings.bpm.toDouble(),
                onChanged: (value) => onBpm(value.round()),
              ),
            ),
          ],
        ),
        DropdownButton<int>(
          value: settings.beatsPerBar,
          underline: const SizedBox.shrink(),
          focusColor: Colors.transparent,
          items: [
            for (final beats in MetronomeSettingsEntity.beatsPerBarOptions)
              DropdownMenuItem(value: beats, child: Text(l10n.x_4(beats))),
          ],
          onChanged: (beats) {
            if (beats != null) {
              onBeatsPerBar(beats);
            }
          },
        ),
        DropdownButton<MetronomeSoundEnum>(
          value: settings.sound,
          underline: const SizedBox.shrink(),
          focusColor: Colors.transparent,
          items: [
            for (final sound in MetronomeSoundEnum.values)
              DropdownMenuItem(
                value: sound,
                child: Text(sound.label(context)),
              ),
          ],
          onChanged: (sound) {
            if (sound != null) {
              onSound(sound);
            }
          },
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.volume_up,
              size: 20,
              color: colorScheme.onSurfaceVariant,
            ),
            SizedBox(
              width: 120,
              child: Slider(value: settings.volume, onChanged: onVolume),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < settings.beatsPerBar; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Icon(
                  Icons.circle,
                  size: i == 0 ? 14 : 10,
                  color: i == beat
                      ? colorScheme.primary
                      : colorScheme.outlineVariant,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
