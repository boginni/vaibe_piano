import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/instrument_view/piano_span_entity.dart';

import '../controllers/piano_store.dart';
import 'piano_key_layout.dart';
import 'piano_keyboard_painter.dart';

class PianoKeyboardWidget extends StatelessWidget {
  const PianoKeyboardWidget({
    super.key,
    required this.store,
    this.span = PianoSpanEntity.full,
    required this.pressedNotes,
    this.expectedNotes = const {},
    this.wrongNotes = const {},
    this.fingers = const {},
    this.noteColors = const {},
    required this.onKeyDown,
    required this.onKeyUp,
    required this.noteNames,
  });

  final PianoStore store;

  /// The keys drawn, sharing the width.
  final PianoSpanEntity span;
  final Set<int> pressedNotes;
  final Map<int, Color> noteColors;
  final Set<int> expectedNotes;
  final Set<int> wrongNotes;
  final Map<int, String> fingers;
  final ValueChanged<int> onKeyDown;
  final ValueChanged<int> onKeyUp;
  final List<String> noteNames;

  void _trackPointer(PointerEvent event, Size size) {
    final note = PianoKeyLayout(
      size,
      span: span,
    ).noteAt(event.localPosition);

    final previousNote = store.pointerNotes[event.pointer];

    if (note == previousNote) {
      return;
    }

    if (previousNote != null) {
      onKeyUp(previousNote);
    }

    if (note != null) {
      store.pointerNotes[event.pointer] = note;
      onKeyDown(note);
    } else {
      store.pointerNotes.remove(event.pointer);
    }
  }

  void _liftPointer(PointerEvent event) {
    final note = store.pointerNotes.remove(event.pointer);

    if (note != null) {
      onKeyUp(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;

        return Listener(
          onPointerDown: (e) => _trackPointer(e, size),
          onPointerMove: (e) => _trackPointer(e, size),
          onPointerUp: _liftPointer,
          onPointerCancel: _liftPointer,
          child: CustomPaint(
            size: size,
            painter: PianoKeyboardPainter(
              pressedNotes: Set.of(pressedNotes),
              expectedNotes: Set.of(expectedNotes),
              wrongNotes: Set.of(wrongNotes),
              fingers: Map.of(fingers),
              noteColors: Map.of(noteColors),
              noteNames: noteNames,
              accent: scheme.primary,
              expected: scheme.tertiary,
              wrong: scheme.error,
              span: span,
            ),
          ),
        );
      },
    );
  }
}
