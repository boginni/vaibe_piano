import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../domain/dto/entities/note_name.dart';
import '../../../domain/dto/entities/piano_range.dart';

// A design-system candidate: it knows nothing of the app.
class PianoKeyboardWidget extends StatefulWidget {
  const PianoKeyboardWidget({
    super.key,
    required this.pressedNotes,
    this.expectedNotes = const {},
    this.wrongNotes = const {},
    this.fingers = const {},
    required this.onKeyDown,
    required this.onKeyUp,
  });

  final Set<int> pressedNotes;

  // Keys to play next, marked until they are pressed.
  final Set<int> expectedNotes;

  // Keys pressed that were not to be played, marked while held.
  final Set<int> wrongNotes;

  // A finger to write on a key ('1' thumb to '5' little finger).
  final Map<int, String> fingers;
  final ValueChanged<int> onKeyDown;
  final ValueChanged<int> onKeyUp;

  @override
  State<PianoKeyboardWidget> createState() => _PianoKeyboardWidgetState();
}

class _PianoKeyboardWidgetState extends State<PianoKeyboardWidget> {
  // Gesture plumbing: which key each finger or mouse button is on.
  final Map<int, int> _pointerNotes = {};

  void _track(PointerEvent event, Size size) {
    final note = _KeyLayout(size).noteAt(event.localPosition);
    final previous = _pointerNotes[event.pointer];
    if (note == previous) {
      return;
    }
    if (previous != null) {
      widget.onKeyUp(previous);
    }
    if (note != null) {
      _pointerNotes[event.pointer] = note;
      widget.onKeyDown(note);
    } else {
      _pointerNotes.remove(event.pointer);
    }
  }

  void _lift(PointerEvent event) {
    final note = _pointerNotes.remove(event.pointer);
    if (note != null) {
      widget.onKeyUp(note);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        return Listener(
          onPointerDown: (e) => _track(e, size),
          onPointerMove: (e) => _track(e, size),
          onPointerUp: _lift,
          onPointerCancel: _lift,
          child: CustomPaint(
            size: size,
            painter: _KeyboardPainter(
              pressedNotes: Set.of(widget.pressedNotes),
              expectedNotes: Set.of(widget.expectedNotes),
              wrongNotes: Set.of(widget.wrongNotes),
              fingers: Map.of(widget.fingers),
              accent: Theme.of(context).colorScheme.primary,
              expected: Theme.of(context).colorScheme.tertiary,
              wrong: Theme.of(context).colorScheme.error,
            ),
          ),
        );
      },
    );
  }
}

class _KeyLayout {
  _KeyLayout(this.size) : whiteWidth = size.width / _whiteCount;

  static const double _blackWidthRatio = 0.62;
  static const double _blackHeightRatio = 0.63;

  static final List<int> _whiteNotes = [
    for (var n = PianoRange.lowest; n <= PianoRange.highest; n++)
      if (!PianoRange.isBlack(n)) n,
  ];
  static final List<int> blackNotes = [
    for (var n = PianoRange.lowest; n <= PianoRange.highest; n++)
      if (PianoRange.isBlack(n)) n,
  ];
  static final int _whiteCount = _whiteNotes.length;

  final Size size;
  final double whiteWidth;

  List<int> get whiteNotes => _whiteNotes;

  Rect whiteRect(int note) {
    final index = _whiteNotes.indexOf(note);
    return Rect.fromLTWH(index * whiteWidth, 0, whiteWidth, size.height);
  }

  // A black key straddles the boundary after the white key below it.
  Rect blackRect(int note) {
    final boundary = (_whiteNotes.indexOf(note - 1) + 1) * whiteWidth;
    final width = whiteWidth * _blackWidthRatio;
    return Rect.fromLTWH(
      boundary - width / 2,
      0,
      width,
      size.height * _blackHeightRatio,
    );
  }

  int? noteAt(Offset position) {
    if (!(Offset.zero & size).contains(position)) return null;
    for (final note in blackNotes) {
      if (blackRect(note).contains(position)) {
        return note;
      }
    }
    final index = (position.dx / whiteWidth).floor();
    return _whiteNotes[index.clamp(0, _whiteCount - 1)];
  }
}

class _KeyboardPainter extends CustomPainter {
  _KeyboardPainter({
    required this.pressedNotes,
    required this.expectedNotes,
    required this.wrongNotes,
    required this.fingers,
    required this.accent,
    required this.expected,
    required this.wrong,
  });

  final Set<int> pressedNotes;
  final Set<int> expectedNotes;
  final Set<int> wrongNotes;
  final Map<int, String> fingers;
  final Color accent;
  final Color expected;
  final Color wrong;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = _KeyLayout(size);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF2A2A30);
    const radius = Radius.circular(4);

    for (final note in layout.whiteNotes) {
      final rect = layout.whiteRect(note);
      final shape = RRect.fromRectAndCorners(
        rect,
        bottomLeft: radius,
        bottomRight: radius,
      );
      final pressed = pressedNotes.contains(note);
      canvas.drawRRect(
        shape,
        Paint()
          ..color = wrongNotes.contains(note)
              ? Color.lerp(Colors.white, wrong, 0.7)!
              : pressed
              ? Color.lerp(Colors.white, accent, 0.65)!
              : expectedNotes.contains(note)
              ? Color.lerp(Colors.white, expected, 0.45)!
              : const Color(0xFFF7F5F0),
      );
      canvas.drawRRect(shape, outline);
      if (note % 12 == 0) {
        _paintOctaveLabel(canvas, rect, note);
      }
      _paintFinger(canvas, rect, note, const Color(0xFF17171B));
    }

    for (final note in _KeyLayout.blackNotes) {
      final shape = RRect.fromRectAndCorners(
        layout.blackRect(note),
        bottomLeft: radius,
        bottomRight: radius,
      );
      canvas.drawRRect(
        shape,
        Paint()
          ..color = wrongNotes.contains(note)
              ? wrong
              : pressedNotes.contains(note)
              ? accent
              : expectedNotes.contains(note)
              ? Color.lerp(const Color(0xFF17171B), expected, 0.7)!
              : const Color(0xFF17171B),
      );
      _paintFinger(canvas, layout.blackRect(note), note, Colors.white);
    }
  }

  // Low on the key, over the octave's label, where the finger rests.
  void _paintFinger(Canvas canvas, Rect key, int note, Color color) {
    final finger = fingers[note];
    if (finger == null) {
      return;
    }
    final label = TextPainter(
      text: TextSpan(
        text: finger,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: (key.width * 0.7).clamp(9.0, 18.0),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(
      canvas,
      Offset(
        key.center.dx - label.width / 2,
        key.bottom - key.height * 0.38 - label.height / 2,
      ),
    );
  }

  void _paintOctaveLabel(Canvas canvas, Rect key, int note) {
    final label = TextPainter(
      text: TextSpan(
        text: NoteName.letter(note),
        style: TextStyle(
          color: const Color(0xFF8A8A92),
          fontSize: (key.width * 0.42).clamp(7.0, 12.0),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(
      canvas,
      Offset(key.center.dx - label.width / 2, key.bottom - label.height - 6),
    );
  }

  @override
  bool shouldRepaint(_KeyboardPainter old) =>
      old.accent != accent ||
      old.expected != expected ||
      old.wrong != wrong ||
      !setEquals(old.wrongNotes, wrongNotes) ||
      !mapEquals(old.fingers, fingers) ||
      !setEquals(old.pressedNotes, pressedNotes) ||
      !setEquals(old.expectedNotes, expectedNotes);
}
