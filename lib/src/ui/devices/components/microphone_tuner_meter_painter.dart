import 'package:flutter/material.dart';

class MicrophoneTunerMeterPainter extends CustomPainter {
  const MicrophoneTunerMeterPainter({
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
  bool shouldRepaint(MicrophoneTunerMeterPainter old) =>
      old.cents != cents || old.color != color || old.inTune != inTune;
}
