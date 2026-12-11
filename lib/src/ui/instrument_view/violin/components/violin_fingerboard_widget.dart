import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/instrument_view/bowed_strings_entity.dart';
import '../../../../domain/dto/entities/instrument_view/violin_position.dart';
import '../../../../domain/dto/entities/note_name.dart';
import '../controllers/violin_store.dart';
import 'violin_layout.dart';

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

  void _track(PointerEvent event, Size size) {
    final note = ViolinLayout(
      size,
      zoom: store.zoom,
      strings: strings,
    ).noteAt(event.localPosition);
    final previous = store.pointerNotes[event.pointer];
    if (note == previous) {
      return;
    }
    if (previous != null) {
      onNoteUp(previous);
    }
    if (note == null) {
      store.pointerNotes.remove(event.pointer);
      return;
    }
    store.pointerNotes[event.pointer] = note;
    onNoteDown(note);
  }

  void _lift(PointerEvent event) {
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
      builder: (context, child) => LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          return Listener(
            onPointerDown: (e) => _track(e, size),
            onPointerMove: (e) {
              if (store.pointerNotes.containsKey(e.pointer)) {
                _track(e, size);
              }
            },
            onPointerUp: _lift,
            onPointerCancel: _lift,
            child: ClipRect(
              child: CustomPaint(
                size: size,
                painter: _FingerboardPainter(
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
      ),
    );
  }
}

class _FingerboardPainter extends CustomPainter {
  _FingerboardPainter({
    required this.pressedNotes,
    required this.expectedNotes,
    required this.wrongNotes,
    required this.noteColors,
    required this.noteNames,
    required this.zoom,
    required this.strings,
    required this.accent,
    required this.expected,
    required this.wrong,
    required this.text,
  });

  final Set<int> pressedNotes;
  final Set<int> expectedNotes;
  final Set<int> wrongNotes;
  final Map<int, Color> noteColors;
  final List<String> noteNames;
  final double zoom;
  final BowedStringsEntity strings;
  final Color accent;
  final Color expected;
  final Color wrong;
  final Color text;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = ViolinLayout(size, zoom: zoom, strings: strings);
    final bottom = layout.boardBottom;
    final atNut = layout.boardHalfWidth(layout.nut);
    final atEnd = layout.boardHalfWidth(bottom);
    final center = layout.stringX(0) / 2 + layout.stringX(3) / 2;
    canvas.drawPath(
      Path()
        ..moveTo(center - atNut, layout.nut)
        ..lineTo(center + atNut, layout.nut)
        ..lineTo(center + atEnd, bottom - 10)
        ..quadraticBezierTo(center + atEnd, bottom, center + atEnd - 10, bottom)
        ..lineTo(center - atEnd + 10, bottom)
        ..quadraticBezierTo(center - atEnd, bottom, center - atEnd, bottom - 10)
        ..close(),
      Paint()..color = const Color(0xFF1E1A18),
    );
    canvas.drawRect(
      Rect.fromLTWH(center - atNut, layout.nut - 4, atNut * 2, 5),
      Paint()..color = const Color(0xFFE8E2D6),
    );

    for (var tape = 1; tape < ViolinPosition.tapes.length; tape++) {
      final y = layout.tapeY(tape);
      final label = ViolinPosition.tapes[tape];
      final whole = !label.startsWith('L') && !label.startsWith('H');
      final half = layout.boardHalfWidth(y);
      canvas.drawLine(
        Offset(center - half + 2, y),
        Offset(center + half - 2, y),
        Paint()
          ..color = Colors.white.withValues(alpha: whole ? 0.85 : 0.3)
          ..strokeWidth = whole ? 3 : 1.5,
      );
      _paintText(canvas, label, Offset(14, y), text, 11);
    }
    _paintText(canvas, '0', Offset(14, layout.tapeY(0)), text, 11);

    for (var string = 0; string < 4; string++) {
      final x = layout.stringX(string);
      canvas.drawLine(
        Offset(x, layout.nut - 4),
        Offset(layout.stringX(string, y: bottom), bottom),
        Paint()
          ..color = const Color(0xFFC9C2B4)
          ..strokeWidth = 1.2 + (3 - string) * 0.5,
      );
      _paintText(
        canvas,
        NoteName.pitchName(strings.openStrings[string], noteNames),
        Offset(x, 7),
        text,
        12,
      );
    }

    for (final note in expectedNotes.difference(pressedNotes)) {
      final at = _at(layout, note);
      if (at != null) {
        canvas.drawCircle(
          at,
          11,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = expected,
        );
      }
    }
    for (final note in pressedNotes) {
      final at = _at(layout, note);
      final position = ViolinPosition.of(note, strings: strings);
      if (at == null || position == null) {
        continue;
      }
      canvas.drawCircle(
        at,
        12,
        Paint()
          ..color = wrongNotes.contains(note)
              ? wrong
              : noteColors[note] ?? accent,
      );
      _paintText(canvas, position.label, at, Colors.white, 11, bold: true);
    }
  }

  Offset? _at(ViolinLayout layout, int note) {
    final position = ViolinPosition.of(note, strings: strings);
    if (position == null) {
      return null;
    }
    final y = layout.tapeY(position.tape);
    return Offset(
      layout.stringX(position.string, y: math.max(layout.nut, y)),
      y,
    );
  }

  void _paintText(
    Canvas canvas,
    String value,
    Offset center,
    Color color,
    double size, {
    bool bold = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(_FingerboardPainter old) =>
      old.accent != accent ||
      old.expected != expected ||
      old.wrong != wrong ||
      old.text != text ||
      !setEquals(old.pressedNotes, pressedNotes) ||
      !setEquals(old.expectedNotes, expectedNotes) ||
      !setEquals(old.wrongNotes, wrongNotes) ||
      !mapEquals(old.noteColors, noteColors) ||
      !listEquals(old.noteNames, noteNames) ||
      old.zoom != zoom ||
      old.strings != strings;
}
