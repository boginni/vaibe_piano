import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class FallingNoteSpan {
  const FallingNoteSpan({
    required this.note,
    required this.start,
    required this.end,
    required this.color,
    this.label,
    this.faded = false,
  });

  final int note;
  final double start;
  final double? end;
  final Color color;
  final String? label;
  final bool faded;
}

class FallingNotesWidget extends StatefulWidget {
  const FallingNotesWidget({
    super.key,
    required this.now,
    required this.notes,
    required this.lane,
    required this.window,
    this.rising = false,
    this.markers = false,
    this.guides,
    this.wake,
    this.idle,
    this.markerWidth = 6,
    this.badge = Colors.black,
    this.onBadge = Colors.white,
  });

  final double Function() now;
  final Iterable<FallingNoteSpan> Function() notes;

  final ({double left, double width})? Function(int note, double width) lane;
  final double window;
  final bool rising;

  final bool markers;

  final List<double> Function(double width)? guides;

  final Listenable? wake;
  final bool Function()? idle;
  final double markerWidth;

  // A marker's label sits on this, ringed in the note's color, so it reads
  // whatever that color is.
  final Color badge;
  final Color onBadge;

  @override
  State<FallingNotesWidget> createState() => _FallingNotesWidgetState();
}

class _FallingNotesWidgetState extends State<FallingNotesWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _frame = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_tick)..start();
    widget.wake?.addListener(_wakeUp);
  }

  @override
  void didUpdateWidget(FallingNotesWidget old) {
    super.didUpdateWidget(old);
    if (old.wake != widget.wake) {
      old.wake?.removeListener(_wakeUp);
      widget.wake?.addListener(_wakeUp);
    }
    _wakeUp();
  }

  void _tick(Duration _) {
    _frame.value++;
    if (widget.idle?.call() ?? false) {
      _ticker.stop();
    }
  }

  void _wakeUp() {
    if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    widget.wake?.removeListener(_wakeUp);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ClipRect(
    child: CustomPaint(
      size: Size.infinite,
      painter: _FallingNotesPainter(
        widget,
        repaint: _frame,
        guide: Theme.of(context).colorScheme.outlineVariant,
      ),
    ),
  );
}

class _FallingNotesPainter extends CustomPainter {
  _FallingNotesPainter(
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
      final (double top, double bottom) = widget.rising
          ? (
              size.height - (now - span.start) * perUnit,
              size.height - (now - end) * perUnit,
            )
          : (
              size.height - (end - now) * perUnit,
              size.height - (span.start - now) * perUnit,
            );
      if (bottom < 0 || top > size.height || bottom <= top) {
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
          faded: span.faded,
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
      if (label != null && rect.height > 14 && rect.width > 8) {
        _paintLabel(canvas, rect, label, span.color, faded: span.faded);
      }
    }
  }

  void _paintMarker(
    Canvas canvas,
    ({double left, double width}) lane,
    double top,
    double bottom,
    Color color,
    String? label, {
    required bool faded,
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
          color: faded ? widget.onBadge.withValues(alpha: 0.6) : widget.onBadge,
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
    required bool faded,
  }) {
    final light =
        !faded &&
        ThemeData.estimateBrightnessForColor(color) == Brightness.light;
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: light ? Colors.black : Colors.white,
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
  bool shouldRepaint(_FallingNotesPainter old) =>
      old.widget != widget || old.guide != guide;
}
