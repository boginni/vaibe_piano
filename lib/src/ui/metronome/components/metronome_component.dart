import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../../domain/dto/entities/metronome/metronome_tick_sound_enum.dart';
import '../../app/extensions/context_extensions.dart';
import '../../app/extensions/metronome_tick_sound_extensions.dart';

class MetronomeComponent extends StatelessWidget {
  const MetronomeComponent({
    super.key,
    required this.settings,
    required this.running,
    required this.currentBeat,
    required this.onRunningToggled,
    required this.onBpmChanged,
    required this.onBeatsPerBarChanged,
    required this.onTickSoundChanged,
    required this.onVolumeChanged,
  });

  final MetronomeSettingsEntity settings;
  final bool running;

  final int? currentBeat;

  final VoidCallback onRunningToggled;
  final ValueChanged<int> onBpmChanged;
  final ValueChanged<int> onBeatsPerBarChanged;
  final ValueChanged<MetronomeTickSoundEnum> onTickSoundChanged;
  final ValueChanged<double> onVolumeChanged;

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
          onPressed: onRunningToggled,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l10n.slower,
              icon: const Icon(Icons.remove),
              onPressed: () => onBpmChanged(settings.bpm - 1),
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
              onPressed: () => onBpmChanged(settings.bpm + 1),
            ),
            SizedBox(
              width: 200,
              child: Slider(
                min: MetronomeSettingsEntity.minBpm.toDouble(),
                max: MetronomeSettingsEntity.maxBpm.toDouble(),
                value: settings.bpm.toDouble(),
                onChanged: (value) => onBpmChanged(value.round()),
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
              onBeatsPerBarChanged(beats);
            }
          },
        ),
        DropdownButton<MetronomeTickSoundEnum>(
          value: settings.tickSound,
          underline: const SizedBox.shrink(),
          focusColor: Colors.transparent,
          items: [
            for (final sound in MetronomeTickSoundEnum.values)
              DropdownMenuItem(
                value: sound,
                child: Text(sound.label(context)),
              ),
          ],
          onChanged: (sound) {
            if (sound != null) {
              onTickSoundChanged(sound);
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
              child: Slider(value: settings.volume, onChanged: onVolumeChanged),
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
                  color: i == currentBeat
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
