import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/instrument_view/piano_span_entity.dart';
import 'piano_key_layout.dart';

class PianoSpanStripPainter extends CustomPainter {
  PianoSpanStripPainter({required this.span, required this.frame});

  final PianoSpanEntity span;
  final Color frame;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = PianoKeyLayout(size);
    final outside = Paint()..color = const Color(0x99000000);

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFF7F5F0),
    );

    final line = Paint()
      ..color = const Color(0xFFB0ADA6)
      ..strokeWidth = 1;

    for (final note in layout.whiteNotes) {
      final keyLeft = layout.whiteRect(note).left;

      canvas.drawLine(Offset(keyLeft, 0), Offset(keyLeft, size.height), line);
    }

    final black = Paint()..color = const Color(0xFF17171B);

    for (final note in layout.blackNotes) {
      canvas.drawRect(layout.blackRect(note), black);
    }

    final shownKeys = Rect.fromLTRB(
      layout.keyRect(span.lowest).left,
      0,
      layout.keyRect(span.highest).right,
      size.height,
    );

    canvas
      ..drawRect(Rect.fromLTRB(0, 0, shownKeys.left, size.height), outside)
      ..drawRect(
        Rect.fromLTRB(shownKeys.right, 0, size.width, size.height),
        outside,
      )
      ..drawRect(
        shownKeys.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = frame,
      );
  }

  @override
  bool shouldRepaint(PianoSpanStripPainter old) =>
      old.span != span || old.frame != frame;
}
