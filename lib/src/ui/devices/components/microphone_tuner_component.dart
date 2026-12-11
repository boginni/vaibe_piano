import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';
import '../../../domain/dto/entities/note_name.dart';

class MicrophoneTunerComponent extends StatelessWidget {
  const MicrophoneTunerComponent({
    super.key,
    required this.pitches,
    required this.noteNames,
    this.compact = false,
    this.inTune = 5,
  });

  // Every note sounding; the first is shown large, the others under it.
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
              pitch == null ? '–' : NoteName.named(pitch.note, noteNames),
              style: (compact ? text.headlineMedium : text.displayLarge)
                  ?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: compact ? 8 : 16,
              children: [
                Text(
                  pitch == null
                      ? l10n.x_hz('–')
                      : l10n.x_hz(pitch.frequency.toStringAsFixed(1)),
                  style: compact ? text.bodySmall : text.titleMedium,
                ),
                Text(
                  cents == null ? l10n.x_cents('–') : centsOf(cents),
                  style: (compact ? text.bodySmall : text.titleMedium)
                      ?.copyWith(
                        color: color,
                      ),
                ),
              ],
            ),
            SizedBox(
              height: 24,
              width: double.infinity,
              child: CustomPaint(
                painter: _MeterPainter(
                  cents: cents,
                  color: color,
                  track: scheme.outlineVariant,
                  centre: scheme.onSurfaceVariant,
                  inTune: inTune,
                ),
              ),
            ),
            if (!compact)
              Text(verdict, style: text.bodyMedium?.copyWith(color: color)),
            if (pitches.length > 1)
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [
                  for (final other in pitches.skip(1))
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: NoteName.named(other.note, noteNames),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          TextSpan(
                            text:
                                ' ${l10n.x_hz(other.frequency.toStringAsFixed(1))} ',
                          ),
                          TextSpan(
                            text: centsOf(other.cents),
                            style: TextStyle(color: colorOf(other.cents)),
                          ),
                        ],
                      ),
                      style: text.bodySmall,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _MeterPainter extends CustomPainter {
  const _MeterPainter({
    required this.cents,
    required this.color,
    required this.track,
    required this.centre,
    required this.inTune,
  });

  final double? cents;
  final Color color;
  final Color track;
  final Color centre;
  final double inTune;

  @override
  void paint(Canvas canvas, Size size) {
    final mid = size.height / 2;
    final half = size.width / 2;
    canvas.drawRRect(
      RRect.fromLTRBR(
        0,
        mid - 2,
        size.width,
        mid + 2,
        const Radius.circular(2),
      ),
      Paint()..color = track,
    );
    final tick = Paint()
      ..color = centre
      ..strokeWidth = 2;
    canvas.drawLine(Offset(half, 0), Offset(half, size.height), tick);
    final inTune = half * this.inTune / 50;
    canvas.drawRect(
      Rect.fromLTRB(half - inTune, mid - 4, half + inTune, mid + 4),
      Paint()..color = centre.withValues(alpha: 0.3),
    );
    final cents = this.cents;
    if (cents == null) {
      return;
    }
    final x = half + half * (cents.clamp(-50, 50) / 50);
    canvas.drawCircle(
      Offset(x, mid),
      size.height / 2 - 2,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.cents != cents || old.color != color || old.inTune != inTune;
}
