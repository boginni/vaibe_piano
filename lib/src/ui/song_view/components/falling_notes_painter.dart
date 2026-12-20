import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'falling_notes_widget.dart';
import 'records/note_lane_record.dart';

class FallingNotesPainter extends CustomPainter {
  FallingNotesPainter(
    this.widget, {
    required super.repaint,
    required this.guide,
  });

  final FallingNotesWidget widget;
  final Color guide;

  @override
  void paint(Canvas canvas, Size size) {
    final guides = widget.guides?.call(size.width) ?? const [];

    final line = Paint()
      ..color = guide.withValues(alpha: 0.5)
      ..strokeWidth = 1;

    for (final x in guides) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }

    final now = widget.now();
    final perUnit = size.height / widget.window;

    for (final span in widget.notes()) {
      final lane = widget.lane(span.note, size.width);

      if (lane == null) {
        continue;
      }

      final end = span.end ?? now;
      final top = widget.rising
          ? size.height - (now - span.start) * perUnit
          : size.height - (end - now) * perUnit;

      final bottom = widget.rising
          ? size.height - (now - end) * perUnit
          : size.height - (span.start - now) * perUnit;

      final hasNothingToDraw = bottom < 0 || top > size.height || bottom <= top;

      if (hasNothingToDraw) {
        continue;
      }

      final color = span.faded
          ? span.color.withValues(alpha: 0.35)
          : span.color;

      if (widget.markers) {
        _paintMarker(
          canvas,
          lane,
          top,
          bottom,
          color,
          span.label,
          isFaded: span.faded,
        );

        continue;
      }

      final rect = Rect.fromLTRB(
        lane.left + 1,
        top,
        lane.left + lane.width - 1,
        bottom - 1,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        Paint()..color = color,
      );

      final label = span.label;

      final canFitLabel = rect.height > 14 && rect.width > 8;

      if (label != null && canFitLabel) {
        _paintLabel(canvas, rect, label, span.color, isFaded: span.faded);
      }
    }
  }

  void _paintMarker(
    Canvas canvas,
    NoteLaneRecord lane,
    double top,
    double bottom,
    Color color,
    String? label, {
    required bool isFaded,
  }) {
    final center = lane.left + lane.width / 2;
    final paint = Paint()..color = color;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          center - widget.markerWidth / 2,
          top,
          center + widget.markerWidth / 2,
          bottom - 1,
        ),
        Radius.circular(widget.markerWidth / 2),
      ),
      paint,
    );

    if (label == null) {
      return;
    }

    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: isFaded
              ? widget.onBadge.withValues(alpha: 0.6)
              : widget.onBadge,
          fontWeight: FontWeight.w800,
          fontSize: 22,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final badge = Rect.fromCenter(
      center: Offset(
        center,
        widget.rising
            ? top + text.height / 2 + 2
            : bottom - text.height / 2 - 2,
      ),
      width: math.max(text.width + 16, text.height + 6),
      height: text.height + 6,
    );
    final shape = RRect.fromRectAndRadius(
      badge,
      Radius.circular(badge.height / 2),
    );

    canvas
      ..drawRRect(shape, Paint()..color = widget.badge)
      ..drawRRect(
        shape.deflate(1.5),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );

    text.paint(canvas, badge.center - Offset(text.width / 2, text.height / 2));
  }

  void _paintLabel(
    Canvas canvas,
    Rect rect,
    String label,
    Color color, {
    required bool isFaded,
  }) {
    final isLight =
        !isFaded &&
        ThemeData.estimateBrightnessForColor(color) == Brightness.light;
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: isLight ? Colors.black : Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: (rect.width * 0.5).clamp(8.0, 16.0),
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout(maxWidth: rect.width);
    final y = widget.rising ? rect.top + 2 : rect.bottom - text.height - 2;

    text.paint(canvas, Offset(rect.center.dx - text.width / 2, y));
  }

  @override
  bool shouldRepaint(FallingNotesPainter old) =>
      old.widget != widget || old.guide != guide;
}
