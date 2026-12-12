import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../controllers/note_effects_store.dart';

// Draws the effects over an instrument, each where its note is played. It
// may paint past its bounds, as the light of a key does.
class NoteEffectsWidget extends StatefulWidget {
  const NoteEffectsWidget({
    super.key,
    required this.store,
    required this.place,
    required this.color,
    this.extent = 320,
  });

  final NoteEffectsStore store;

  // Where a note is, in the size given; null when it isn't on the
  // instrument.
  final Offset? Function(int note, Size size) place;
  final Color Function(NoteEffectEntry entry) color;

  // The side of the square an effect is drawn in.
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
    _ticker = createTicker(_tick);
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

  void _tick(Duration _) {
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
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: NoteEffectsPainter(
          widget,
          repaint: _frame,
          // Light adds up in the dark; on white it would not show.
          blend: Theme.of(context).brightness == Brightness.dark
              ? BlendMode.plus
              : BlendMode.srcOver,
        ),
      ),
    ),
  );
}

class NoteEffectsPainter extends CustomPainter {
  NoteEffectsPainter(
    this.widget, {
    required super.repaint,
    required this.blend,
  });

  final NoteEffectsWidget widget;
  final BlendMode blend;

  @override
  void paint(Canvas canvas, Size size) {
    final store = widget.store;
    final now = store.now;
    final extent = widget.extent;
    for (final entry in store.effects) {
      final shader = store.shaders[entry.effect];
      final at = widget.place(entry.note, size);
      if (shader == null || at == null) {
        continue;
      }
      final end = entry.end;
      final color = widget.color(entry);
      shader
        ..setFloat(0, extent)
        ..setFloat(1, extent)
        ..setFloat(2, now - entry.start)
        ..setFloat(3, end == null ? -1 : now - end)
        ..setFloat(4, entry.strength)
        ..setFloat(5, color.r)
        ..setFloat(6, color.g)
        ..setFloat(7, color.b)
        ..setFloat(8, color.a);
      canvas
        ..save()
        ..translate(at.dx - extent / 2, at.dy - extent / 2)
        ..drawRect(
          Offset.zero & Size.square(extent),
          Paint()
            ..shader = shader
            ..blendMode = blend,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(NoteEffectsPainter old) =>
      old.widget != widget || old.blend != blend;
}
