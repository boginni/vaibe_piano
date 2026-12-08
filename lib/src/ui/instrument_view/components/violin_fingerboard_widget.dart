import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/violin_position.dart';

// A design-system candidate: it knows nothing of the app. A violin's
// fingerboard seen from above, the nut at the top: the four strings, G to E
// from the left, the tapes a learner's violin has at their real distances,
// and a dot where each note held is played in first position. A press on a
// string at a tape plays that note.
class ViolinFingerboardWidget extends StatefulWidget {
  const ViolinFingerboardWidget({
    super.key,
    required this.pressedNotes,
    this.expectedNotes = const {},
    this.wrongNotes = const {},
    this.noteColors = const {},
    required this.onNoteDown,
    required this.onNoteUp,
  });

  final Set<int> pressedNotes;
  final Set<int> expectedNotes;
  final Set<int> wrongNotes;
  final Map<int, Color> noteColors;
  final ValueChanged<int> onNoteDown;
  final ValueChanged<int> onNoteUp;

  @override
  State<ViolinFingerboardWidget> createState() =>
      _ViolinFingerboardWidgetState();
}

class _ViolinFingerboardWidgetState extends State<ViolinFingerboardWidget> {
  // Which note each pointer holds while it is down.
  final Map<int, int> _pointerNotes = {};

  void _track(PointerEvent event, Size size) {
    final note = ViolinLayout(size).noteAt(event.localPosition);
    final previous = _pointerNotes[event.pointer];
    if (note == previous) {
      return;
    }
    if (previous != null) {
      widget.onNoteUp(previous);
    }
    if (note == null) {
      _pointerNotes.remove(event.pointer);
      return;
    }
    _pointerNotes[event.pointer] = note;
    widget.onNoteDown(note);
  }

  void _lift(PointerEvent event) {
    final note = _pointerNotes.remove(event.pointer);
    if (note != null) {
      widget.onNoteUp(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Listener(
          onPointerDown: (e) => _track(e, size),
          onPointerMove: (e) {
            if (_pointerNotes.containsKey(e.pointer)) {
              _track(e, size);
            }
          },
          onPointerUp: _lift,
          onPointerCancel: _lift,
          child: ClipRect(
            child: CustomPaint(
              size: size,
              painter: _FingerboardPainter(
                pressedNotes: Set.of(widget.pressedNotes),
                expectedNotes: Set.of(widget.expectedNotes),
                wrongNotes: Set.of(widget.wrongNotes),
                noteColors: Map.of(widget.noteColors),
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
  }
}

// Where the fingerboard, the strings and the tapes are in `size`, at a real
// violin's proportions (in millimetres, scaled to fit): the board narrows
// to the nut and the strings close in with it; first position takes the
// top part of the board, the rest stays empty as on the instrument.
class ViolinLayout {
  const ViolinLayout(this.size);

  // Room for the tape labels on the left and the string names on top.
  static const double labels = 28;
  static const double nut = 26;
  static const double _margin = 8;

  // Nut to bridge, the string length the tapes divide.
  static const double _scaleLength = 328;
  static const double _boardLength = 270;
  static const double _boardAtNut = 24;
  static const double _boardAtEnd = 42;

  // From the G string to the E, at the nut and at the bridge.
  static const double _spreadAtNut = 16.5;
  static const double _spreadAtBridge = 34;

  final Size size;

  // Larger than the board fitting the height: first position, the part
  // played, gets more room, and the empty end runs off the bottom.
  static const double zoom = 1.3;

  // Pixels per millimetre: the board's width fits, and its length up to
  // `zoom` times the height.
  double get _scale => math.max(
    0,
    math.min(
      (size.height - nut - _margin) / _boardLength * zoom,
      (size.width - labels - _margin) / _boardAtEnd,
    ),
  );

  double get _centerX => labels + (size.width - labels) / 2;

  double get boardBottom => nut + _boardLength * _scale;

  double _millimetresDown(double y) => (y - nut) / math.max(_scale, 1e-9);

  // Half the board's width at `y`.
  double boardHalfWidth(double y) {
    final along = (_millimetresDown(y) / _boardLength).clamp(0.0, 1.0);
    return (_boardAtNut + (_boardAtEnd - _boardAtNut) * along) / 2 * _scale;
  }

  // The string's centre at `y` (the nut when not given): the strings spread
  // out towards the bridge.
  double stringX(int string, {double y = nut}) {
    final along = (_millimetresDown(y) / _scaleLength).clamp(0.0, 1.0);
    final spread =
        (_spreadAtNut + (_spreadAtBridge - _spreadAtNut) * along) * _scale;
    return _centerX + spread * (string / 3 - 0.5);
  }

  // Down the string as on a real one: each semitone a little shorter.
  double tapeY(int tape) {
    if (tape == 0) {
      return nut - 12;
    }
    return nut + _scaleLength * (1 - math.pow(2, -tape / 12)) * _scale;
  }

  int? noteAt(Offset position) {
    if (!(Offset.zero & size).contains(position)) {
      return null;
    }
    var tape = 0;
    for (var t = 1; t < ViolinPosition.tapes.length; t++) {
      if ((position.dy - tapeY(t)).abs() < (position.dy - tapeY(tape)).abs()) {
        tape = t;
      }
    }
    final y = math.max(nut, tapeY(tape));
    var string = 0;
    for (var s = 1; s < 4; s++) {
      if ((position.dx - stringX(s, y: y)).abs() <
          (position.dx - stringX(string, y: y)).abs()) {
        string = s;
      }
    }
    return ViolinPosition.openStrings[string] + tape;
  }
}

class _FingerboardPainter extends CustomPainter {
  _FingerboardPainter({
    required this.pressedNotes,
    required this.expectedNotes,
    required this.wrongNotes,
    required this.noteColors,
    required this.accent,
    required this.expected,
    required this.wrong,
    required this.text,
  });

  final Set<int> pressedNotes;
  final Set<int> expectedNotes;
  final Set<int> wrongNotes;
  final Map<int, Color> noteColors;
  final Color accent;
  final Color expected;
  final Color wrong;
  final Color text;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = ViolinLayout(size);
    final bottom = layout.boardBottom;
    final atNut = layout.boardHalfWidth(ViolinLayout.nut);
    final atEnd = layout.boardHalfWidth(bottom);
    final center = layout.stringX(0) / 2 + layout.stringX(3) / 2;
    canvas.drawPath(
      Path()
        ..moveTo(center - atNut, ViolinLayout.nut)
        ..lineTo(center + atNut, ViolinLayout.nut)
        ..lineTo(center + atEnd, bottom - 10)
        ..quadraticBezierTo(center + atEnd, bottom, center + atEnd - 10, bottom)
        ..lineTo(center - atEnd + 10, bottom)
        ..quadraticBezierTo(center - atEnd, bottom, center - atEnd, bottom - 10)
        ..close(),
      Paint()..color = const Color(0xFF1E1A18),
    );
    canvas.drawRect(
      Rect.fromLTWH(center - atNut, ViolinLayout.nut - 4, atNut * 2, 5),
      Paint()..color = const Color(0xFFE8E2D6),
    );

    // The tapes: the whole ones white, the low and high ones fainter.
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
        Offset(x, ViolinLayout.nut - 4),
        Offset(layout.stringX(string, y: bottom), bottom),
        Paint()
          ..color = const Color(0xFFC9C2B4)
          ..strokeWidth = 1.2 + (3 - string) * 0.5,
      );
      _paintText(canvas, 'GDAE'[string], Offset(x, 7), text, 12);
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
      final position = ViolinPosition.of(note);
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
    final position = ViolinPosition.of(note);
    if (position == null) {
      return null;
    }
    final y = layout.tapeY(position.tape);
    return Offset(
      layout.stringX(position.string, y: math.max(ViolinLayout.nut, y)),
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
      !mapEquals(old.noteColors, noteColors);
}
