import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

// A note as a bar: from `start` to `end` in the widget's time (quarter notes,
// seconds); a null end is still sounding.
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

// A design-system candidate: it knows nothing of the app. Notes fall onto
// the bottom edge as `now` reaches them, `window` time units ahead filling
// the height; or, `rising`, they rise from the bottom edge once played. It
// repaints every frame (a Ticker that only animates what it is given), or,
// given `idle`, until it says nothing moves, then waits for `wake`.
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
  });

  final double Function() now;
  final Iterable<FallingNoteSpan> Function() notes;

  // Where a note's bar goes across the width, null when it has none.
  final ({double left, double width})? Function(int note, double width) lane;
  final double window;
  final bool rising;

  // Notes as a thin line with their label in a badge where they start, for
  // when the label is what has to be read (a violin's finger), rather than
  // a bar filling the lane.
  final bool markers;

  // Faint lines down the width (the strings, the octaves).
  final List<double> Function(double width)? guides;

  final Listenable? wake;
  final bool Function()? idle;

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
        _paintMarker(canvas, lane, top, bottom, color, span.label);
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
        _paintLabel(canvas, rect, label);
      }
    }
  }

  static const _markerWidth = 6.0;

  void _paintMarker(
    Canvas canvas,
    ({double left, double width}) lane,
    double top,
    double bottom,
    Color color,
    String? label,
  ) {
    final center = lane.left + lane.width / 2;
    final paint = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(
          center - _markerWidth / 2,
          top,
          center + _markerWidth / 2,
          bottom - 1,
        ),
        const Radius.circular(_markerWidth / 2),
      ),
      paint,
    );
    final text = TextPainter(
      text: TextSpan(
        text: label ?? '',
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 24,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    // Where the note starts: its bottom while falling, its top rising.
    final badge = Rect.fromCenter(
      center: Offset(
        center,
        widget.rising
            ? top + text.height / 2 + 2
            : bottom - text.height / 2 - 2,
      ),
      width: text.width + 16,
      height: text.height + 6,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(badge, Radius.circular(badge.height / 2)),
      paint,
    );
    text.paint(canvas, badge.center - Offset(text.width / 2, text.height / 2));
  }

  void _paintLabel(Canvas canvas, Rect rect, String label) {
    final text = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.white,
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
