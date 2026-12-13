import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/instrument_view/bowed_strings_entity.dart';
import '../controllers/violin_store.dart';
import 'violin_layout.dart';
import 'violin_fingerboard_painter.dart';

class ViolinFingerboardWidget extends StatelessWidget {
  const ViolinFingerboardWidget({
    super.key,
    required this.store,
    required this.pressedNotes,
    this.expectedNotes = const {},
    this.wrongNotes = const {},
    this.noteColors = const {},
    required this.onNoteDown,
    required this.onNoteUp,
    required this.noteNames,
    this.strings = BowedStringsEntity.violin,
  });

  final ViolinStore store;
  final BowedStringsEntity strings;
  final Set<int> pressedNotes;
  final Set<int> expectedNotes;
  final Set<int> wrongNotes;
  final Map<int, Color> noteColors;
  final ValueChanged<int> onNoteDown;
  final ValueChanged<int> onNoteUp;
  final List<String> noteNames;

  void _trackPointer(PointerEvent event, Size size) {
    final note = ViolinLayout(
      size,
      zoom: store.zoom,
      strings: strings,
    ).noteAt(event.localPosition);
    final previousNote = store.pointerNotes[event.pointer];

    if (note == previousNote) {
      return;
    }

    if (previousNote != null) {
      onNoteUp(previousNote);
    }

    if (note == null) {
      store.pointerNotes.remove(event.pointer);

      return;
    }

    store.pointerNotes[event.pointer] = note;
    onNoteDown(note);
  }

  void _liftPointer(PointerEvent event) {
    final note = store.pointerNotes.remove(event.pointer);

    if (note != null) {
      onNoteUp(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;

            return Listener(
              onPointerDown: (e) => _trackPointer(e, size),
              onPointerMove: (event) {
                if (store.pointerNotes.containsKey(event.pointer)) {
                  _trackPointer(event, size);
                }
              },
              onPointerUp: _liftPointer,
              onPointerCancel: _liftPointer,
              child: ClipRect(
                child: CustomPaint(
                  size: size,
                  painter: ViolinFingerboardPainter(
                    pressedNotes: Set.of(pressedNotes),
                    expectedNotes: Set.of(expectedNotes),
                    wrongNotes: Set.of(wrongNotes),
                    noteColors: Map.of(noteColors),
                    noteNames: noteNames,
                    zoom: store.zoom,
                    strings: strings,
                    accent: scheme.primary,
                    expected: scheme.tertiary,
                    wrong: scheme.error,
                    text: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
