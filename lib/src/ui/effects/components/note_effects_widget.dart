import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../controllers/note_effects_store.dart';
import 'note_effects_painter.dart';

class NoteEffectsWidget extends StatefulWidget {
  const NoteEffectsWidget({
    super.key,
    required this.store,
    required this.place,
    required this.color,
    this.extent = 320,
  });

  final NoteEffectsStore store;

  /// The place of a note in a [Size], null off the instrument.
  final Offset? Function(int note, Size size) place;
  final Color Function(NoteEffectItemStore entry) color;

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

    store.removeOver(now);

    _frame.value++;

    if (store.effects.isEmpty) {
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
