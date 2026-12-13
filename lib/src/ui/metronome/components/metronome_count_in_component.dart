import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/metronome/metronome_settings_entity.dart';
import '../../app/extensions/context_extensions.dart';

class MetronomeCountInComponent extends StatelessWidget {
  const MetronomeCountInComponent({
    super.key,
    required this.countIn,
    required this.onCountIn,
  });

  final int countIn;
  final ValueChanged<int> onCountIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Tooltip(
      message: l10n.count_in_before_playback_starting_over_and_each_new_try,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 20,
            color: context.colorScheme.onSurfaceVariant,
          ),
          DropdownButton<int>(
            value: countIn,
            underline: const SizedBox.shrink(),
            focusColor: Colors.transparent,
            items: [
              for (final beats in MetronomeSettingsEntity.countInOptions)
                DropdownMenuItem(
                  value: beats,
                  child: Text(
                    beats == 0
                        ? l10n.no_count_in
                        : l10n.x_beats_before_the_start(beats),
                  ),
                ),
            ],
            onChanged: (beats) {
              if (beats != null) {
                onCountIn(beats);
              }
            },
          ),
        ],
      ),
    );
  }
}
