import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';

/// The notes sounding side by side, each as wide as its share of their
/// strengths, the first in the tuner's color; an empty track in silence, so
/// the card keeps its size.
class MicrophoneTunerSharesPainter extends CustomPainter {
  const MicrophoneTunerSharesPainter({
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
    final barShape = RRect.fromRectAndRadius(Offset.zero & size, radius);

    canvas.drawRRect(barShape, Paint()..color = track.withValues(alpha: 0.4));

    final total = pitches.fold(0.0, (sum, p) => sum + p.strength);

    if (total <= 0) {
      return;
    }

    canvas
      ..save()
      ..clipRRect(barShape);

    var x = 0.0;

    for (var i = 0; i < pitches.length; i++) {
      final share = pitches[i].strength / total;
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
  bool shouldRepaint(MicrophoneTunerSharesPainter old) =>
      !listEquals(old.names, names) ||
      old.first != first ||
      old.others != others ||
      old.track != track ||
      old.pitches.length != pitches.length ||
      [
        for (var i = 0; i < pitches.length; i++)
          if (pitches[i].strength != old.pitches[i].strength) i,
      ].isNotEmpty;
}
