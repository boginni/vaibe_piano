import 'package:flutter/material.dart';

import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';
import 'piano_keyboard_widget.dart';
import 'violin_fingerboard_widget.dart';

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
    required this.noteNames,
  });

  static const violinWidth = 234.0;

  final InstrumentViewEnum view;
  final Set<int> notes;
  final Set<int> expectedNotes;
  final Set<int> wrongNotes;
  final Map<int, String> fingers;
  final Map<int, Color> noteColors;
  final ValueChanged<int> onNoteDown;
  final ValueChanged<int> onNoteUp;
  final List<String> noteNames;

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
        noteNames: noteNames,
      ),
    ),
  };

  Widget _piano() => LayoutBuilder(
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
        noteNames: noteNames,
      ),
    ),
  );
}
