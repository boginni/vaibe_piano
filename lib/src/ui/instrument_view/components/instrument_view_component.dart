import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import '../piano/components/piano_keyboard_widget.dart';
import '../piano/components/piano_span_strip_widget.dart';
import '../piano/controllers/piano_store.dart';
import '../violin/components/violin_fingerboard_widget.dart';
import '../violin/controllers/violin_store.dart';

class InstrumentViewComponent extends StatelessWidget {
  const InstrumentViewComponent({
    super.key,
    required this.view,
    required this.pianoStore,
    required this.violinStore,
    required this.notes,
    required this.expectedNotes,
    required this.wrongNotes,
    required this.fingers,
    this.noteColors = const {},
    required this.onNoteDown,
    required this.onNoteUp,
    required this.noteNames,
    required this.onMoveSpan,
    required this.onShowSpanAround,
  });

  final InstrumentViewEnum view;
  final PianoStore pianoStore;
  final ViolinStore violinStore;
  final Set<int> notes;
  final Set<int> expectedNotes;
  final Set<int> wrongNotes;
  final Map<int, String> fingers;
  final Map<int, Color> noteColors;
  final ValueChanged<int> onNoteDown;
  final ValueChanged<int> onNoteUp;
  final List<String> noteNames;
  final ValueChanged<int> onMoveSpan;
  final ValueChanged<int> onShowSpanAround;

  @override
  Widget build(BuildContext context) {
    return switch (view) {
      InstrumentViewEnum.piano => ListenableBuilder(
        listenable: pianoStore,
        builder: (context, child) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final keyboard = PianoKeyboardWidget(
                store: pianoStore,
                span: pianoStore.spanAt(width),
                pressedNotes: notes,
                expectedNotes: expectedNotes,
                wrongNotes: wrongNotes,
                fingers: fingers,
                noteColors: noteColors,
                onKeyDown: onNoteDown,
                onKeyUp: onNoteUp,
                noteNames: noteNames,
              );

              if (pianoStore.isSpanShownAt(width) == false) {
                return SizedBox(
                  height: (width / 52 * 6).clamp(120.0, 280.0),
                  child: keyboard,
                );
              }

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: 140, child: keyboard),
                  PianoSpanStripWidget(
                    span: pianoStore.span,
                    onMove: onMoveSpan,
                    onShowAround: onShowSpanAround,
                  ),
                ],
              );
            },
          );
        },
      ),
      InstrumentViewEnum.violin ||
      InstrumentViewEnum.viola => ListenableBuilder(
        listenable: violinStore,
        builder: (context, child) {
          return SizedBox(
            width: violinStore.width * view.strings!.sizeToViolin,
            child: child,
          );
        },
        child: ViolinFingerboardWidget(
          store: violinStore,
          strings: view.strings!,
          pressedNotes: notes,
          expectedNotes: expectedNotes,
          wrongNotes: wrongNotes,
          noteColors: noteColors,
          onNoteDown: onNoteDown,
          onNoteUp: onNoteUp,
          noteNames: noteNames,
        ),
      ),
    };
  }
}
