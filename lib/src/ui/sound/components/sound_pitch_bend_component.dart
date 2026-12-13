import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../app/extensions/context_extensions.dart';

class SoundPitchBendComponent extends StatelessWidget {
  const SoundPitchBendComponent({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;

    return SizedBox(
      width: 96,
      child: Column(
        spacing: 4,
        children: [
          Text(
            context.l10n.pitch_bend,
            style: context.textTheme.labelLarge,
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: 300,
            child: RotatedBox(
              quarterTurns: 3,
              child: Slider(
                min: -1,
                value: value.clamp(-1, 1),
                onChanged: onChanged,
                onChangeEnd: onChanged == null ? null : (_) => onChanged(0),
              ),
            ),
          ),
          Text(
            context.l10n.bends_every_note_springs_back_when_let_go,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
