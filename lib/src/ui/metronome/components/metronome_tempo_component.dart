import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';
import 'package:metronome/metronome.dart';

import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../app/extensions/context_extensions.dart';

class MetronomeTempoComponent extends StatelessWidget {
  const MetronomeTempoComponent({
    super.key,
    required this.bpm,
    required this.following,
    required this.onBpmChanged,
  });

  final int bpm;
  final bool following;
  final ValueChanged<int> onBpmChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const min = MetronomeSettingsEntity.minBpm;
    const max = MetronomeSettingsEntity.maxBpm;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: l10n.slower,
          icon: const Icon(Icons.remove),
          onPressed: following ? null : () => onBpmChanged(bpm - 1),
        ),
        SizedBox(
          width: 92,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.x_bpm(bpm),
                style: context.textTheme.titleMedium,
              ),
              Text(
                TempoNameEnum.of(bpm).label,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.faster,
          icon: const Icon(Icons.add),
          onPressed: following ? null : () => onBpmChanged(bpm + 1),
        ),
        SizedBox(
          width: 200,
          child: Slider(
            min: min.toDouble(),
            max: max.toDouble(),
            value: bpm.clamp(min, max).toDouble(),
            onChanged: following
                ? null
                : (value) => onBpmChanged(value.round()),
          ),
        ),
      ],
    );
  }
}
