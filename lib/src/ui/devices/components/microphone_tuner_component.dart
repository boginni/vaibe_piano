import 'package:app_l10n/app_l10n.dart';
import 'package:flutter/foundation.dart';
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
                painter: _SharesPainter(
                  pitches: pitches,
                  names: [
                    for (final p in pitches) NoteName.named(p.note, noteNames),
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

// The notes sounding side by side, each as wide as its share of their
// strengths, the first in the tuner's color; an empty track in silence, so
// the card keeps its size.
class _SharesPainter extends CustomPainter {
  const _SharesPainter({
    required this.pitches,
    required this.names,
    required this.first,
    required this.others,
    required this.onFirst,
    required this.onOthers,
    required this.track,
    required this.label,
  });

  final List<HeardPitchEntity> pitches;
  final List<String> names;
  final Color first;
  final Color others;
  final Color onFirst;
  final Color onOthers;
  final Color track;
  final TextStyle? label;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    final whole = RRect.fromRectAndRadius(Offset.zero & size, radius);
    canvas.drawRRect(whole, Paint()..color = track.withValues(alpha: 0.4));
    final total = pitches.fold(0.0, (sum, p) => sum + p.strength);
    if (total <= 0) {
      return;
    }
    canvas
      ..save()
      ..clipRRect(whole);
    var x = 0.0;
    for (final (i, pitch) in pitches.indexed) {
      final share = pitch.strength / total;
      final width = size.width * share;
      final rect = Rect.fromLTWH(x, 0, width, size.height);
      canvas.drawRect(rect, Paint()..color = i == 0 ? first : others);
      if (i > 0) {
        canvas.drawLine(
          rect.topLeft,
          rect.bottomLeft,
          Paint()
            ..color = track
            ..strokeWidth = 1,
        );
      }
      final text = TextPainter(
        text: TextSpan(
          text: '${names[i]} ${(share * 100).round()}%',
          style: label?.copyWith(color: i == 0 ? onFirst : onOthers),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      if (text.width + 8 <= width) {
        text.paint(
          canvas,
          Offset(
            x + (width - text.width) / 2,
            (size.height - text.height) / 2,
          ),
        );
      }
      x += width;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SharesPainter old) =>
      !listEquals(old.names, names) ||
      old.first != first ||
      old.others != others ||
      old.track != track ||
      old.pitches.length != pitches.length ||
      [
        for (final (i, p) in pitches.indexed)
          if (p.strength != old.pitches[i].strength) i,
      ].isNotEmpty;
}
