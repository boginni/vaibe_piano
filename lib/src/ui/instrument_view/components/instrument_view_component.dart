import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view_enum.dart';
import 'piano_keyboard_widget.dart';
import 'violin_fingerboard_widget.dart';

// The instrument drawn under the song: the notes played (the song's in the
// color of the instrument playing them), the ones the song waits for, the
// wrong ones and their fingers. A piano keyboard across the bottom, or a
// violin's fingerboard down the side; it reports a note pressed or let go on
// it.
class InstrumentViewComponent extends StatelessWidget {
  const InstrumentViewComponent({
    super.key,
    required this.view,
    required this.notes,
    required this.expectedNotes,
    required this.wrongNotes,
    required this.fingers,
    this.noteColors = const {},
    required this.onNoteDown,
    required this.onNoteUp,
  });

  // 30% more than first fitted (180), with ViolinLayout.zoom.
  static const violinWidth = 234.0;

  final InstrumentViewEnum view;
  final Set<int> notes;
  final Set<int> expectedNotes;
  final Set<int> wrongNotes;
  final Map<int, String> fingers;
  final Map<int, Color> noteColors;
  final ValueChanged<int> onNoteDown;
  final ValueChanged<int> onNoteUp;

  @override
  Widget build(BuildContext context) => switch (view) {
    InstrumentViewEnum.piano => _piano(),
    InstrumentViewEnum.violin => SizedBox(
      width: violinWidth,
      child: ViolinFingerboardWidget(
        pressedNotes: notes,
        expectedNotes: expectedNotes,
        wrongNotes: wrongNotes,
        noteColors: noteColors,
        onNoteDown: onNoteDown,
        onNoteUp: onNoteUp,
      ),
    ),
  };

  Widget _piano() => LayoutBuilder(
    // 52 white keys, each about six times as tall as it is wide.
    builder: (context, constraints) => SizedBox(
      height: (constraints.maxWidth / 52 * 6).clamp(120.0, 280.0),
      child: PianoKeyboardWidget(
        pressedNotes: notes,
        expectedNotes: expectedNotes,
        wrongNotes: wrongNotes,
        fingers: fingers,
        noteColors: noteColors,
        onKeyDown: onNoteDown,
        onKeyUp: onNoteUp,
      ),
    ),
  );
}
