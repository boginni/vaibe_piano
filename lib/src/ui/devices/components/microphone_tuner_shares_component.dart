import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/note_name_entity.dart';
import 'microphone_tuner_shares_painter.dart';

class MicrophoneTunerSharesComponent extends StatelessWidget {
  const MicrophoneTunerSharesComponent({
    super.key,
    required this.pitches,
    required this.noteNames,
    required this.color,
    required this.onColor,
    required this.compact,
  });

  final List<HeardPitchEntity> pitches;
  final List<String> noteNames;
  final Color color;
  final Color onColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return SizedBox(
      height: compact ? 16 : 22,
      width: double.infinity,
      child: CustomPaint(
        painter: MicrophoneTunerSharesPainter(
          pitches: pitches,
          names: [
            for (final pitch in pitches)
              NoteNameEntity(pitch.note).named(noteNames),
          ],
          first: color,
          others: scheme.secondaryContainer,
          onOthers: scheme.onSecondaryContainer,
          onFirst: onColor,
          track: scheme.outlineVariant,
          label: compact ? text.labelSmall : text.labelMedium,
        ),
      ),
    );
  }
}
