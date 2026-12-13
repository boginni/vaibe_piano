import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/note_name_entity.dart';
import 'microphone_tuner_meter_painter.dart';
import 'microphone_tuner_shares_painter.dart';

class MicrophoneTunerComponent extends StatelessWidget {
  const MicrophoneTunerComponent({
    super.key,
    required this.pitches,
    required this.noteNames,
    this.compact = false,
    this.inTune = 5,
  });

  /// Every note sounding; the first is shown large, the others under it.
  final List<HeardPitchEntity> pitches;
  final List<String> noteNames;

  final bool compact;

  final double inTune;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final pitch = pitches.firstOrNull;

    final cents = pitch?.cents;

    Color colorOf(double? cents) => cents == null
        ? scheme.onSurfaceVariant
        : cents.abs() <= inTune
        ? scheme.primary
        : scheme.error;

    String centsOf(double cents) => l10n.x_cents(
      '${cents >= 0 ? '+' : '−'}${cents.abs().toStringAsFixed(0)}',
    );

    final color = colorOf(cents);
    final verdict = cents == null
        ? l10n.play_a_note_to_tune
        : cents.abs() <= inTune
        ? l10n.in_tune
        : cents > 0
        ? l10n.sharp
        : l10n.flat;

    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(compact ? 8 : 16),
        child: Column(
          spacing: compact ? 4 : 8,
          children: [
            Text(
              pitch == null ? '–' : NoteNameEntity(pitch.note).named(noteNames),
              maxLines: 1,
              style: (compact ? text.headlineMedium : text.displayLarge)
                  ?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: compact ? 8 : 16,
              children: [
                Flexible(
                  child: Text(
                    pitch == null
                        ? l10n.x_hz('–')
                        : l10n.x_hz(pitch.frequency.toStringAsFixed(1)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: compact ? text.bodySmall : text.titleMedium,
                  ),
                ),
                Flexible(
                  child: Text(
                    cents == null ? l10n.x_cents('–') : centsOf(cents),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (compact ? text.bodySmall : text.titleMedium)
                        ?.copyWith(color: color),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 24,
              width: double.infinity,
              child: CustomPaint(
                painter: MicrophoneTunerMeterPainter(
                  cents: cents,
                  color: color,
                  track: scheme.outlineVariant,
                  centre: scheme.onSurfaceVariant,
                  inTune: inTune,
                ),
              ),
            ),
            if (!compact)
              Text(
                verdict,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium?.copyWith(color: color),
              ),
            SizedBox(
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
                  onFirst: cents == null
                      ? scheme.surface
                      : cents.abs() <= inTune
                      ? scheme.onPrimary
                      : scheme.onError,
                  track: scheme.outlineVariant,
                  label: compact ? text.labelSmall : text.labelMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
