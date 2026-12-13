import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../controllers/note_effects_store.dart';
import 'note_effects_painter.dart';

/// Draws the effects over an instrument, each where its note is played. It
/// may paint past its bounds, as the light of a key does.
class NoteEffectsWidget extends StatefulWidget {
  const NoteEffectsWidget({
    super.key,
    required this.store,
    required this.place,
    required this.color,
    this.extent = 320,
  });

  final NoteEffectsStore store;

  /// Where a note is, in the size given; null when it isn't on the
  /// instrument.
  final Offset? Function(int note, Size size) place;
  final Color Function(NoteEffectItemStore entry) color;

  /// The side of the square an effect is drawn in.
  final double extent;

  @override
  State<NoteEffectsWidget> createState() => _NoteEffectsWidgetState();
}

class _NoteEffectsWidgetState extends State<NoteEffectsWidget>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _frame = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_drawFrame);
    widget.store.addListener(_wakeUp);
  }

  @override
  void didUpdateWidget(NoteEffectsWidget old) {
    super.didUpdateWidget(old);

    if (old.store != widget.store) {
      old.store.removeListener(_wakeUp);
      widget.store.addListener(_wakeUp);
    }
  }

  void _drawFrame(Duration _) {
    final store = widget.store;
    final now = store.now;

    store.effects.removeWhere((e) => e.over(now));

    _frame.value++;

    if (store.effects.isEmpty) {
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
    widget.store.removeListener(_wakeUp);
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: NoteEffectsPainter(
            widget,
            repaint: _frame,
            blend: Theme.of(context).brightness == Brightness.dark
                ? BlendMode.plus
                : BlendMode.srcOver,
          ),
        ),
      ),
    );
  }
}
