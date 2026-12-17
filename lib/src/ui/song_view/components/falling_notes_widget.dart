import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'records/falling_note_record.dart';
import 'falling_notes_painter.dart';
import 'records/note_lane_record.dart';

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
  final Iterable<FallingNoteRecord> Function() notes;

  final NoteLaneRecord? Function(int note, double width) lane;
  final double window;
  final bool rising;

  final bool markers;

  final List<double> Function(double width)? guides;

  final Listenable? wake;
  final bool Function()? idle;
  final double markerWidth;

  /// A marker's label sits on this, ringed in the note's color, so it reads
  /// whatever that color is.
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
    _ticker = createTicker(_drawFrame)..start();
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

  void _drawFrame(Duration _) {
    _frame.value++;

    if (widget.idle?.call() ?? false) {
      _ticker.stop();
    }
  }

  void _wakeUp() {
    if (_ticker.isActive == false) {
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
  Widget build(BuildContext context) {
    return ClipRect(
      child: CustomPaint(
        size: Size.infinite,
        painter: FallingNotesPainter(
          widget,
          repaint: _frame,
          guide: Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
    );
  }
}
