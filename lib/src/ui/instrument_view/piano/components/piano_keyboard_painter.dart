import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/note_name_entity.dart';
import '../../../../domain/dto/entities/instrument_view/piano_span_entity.dart';
import 'piano_key_layout.dart';

class PianoKeyboardPainter extends CustomPainter {
  PianoKeyboardPainter({
    required this.pressedNotes,
    required this.expectedNotes,
    required this.wrongNotes,
    required this.fingers,
    required this.noteColors,
    required this.noteNames,
    required this.accent,
    required this.expected,
    required this.wrong,
    required this.span,
  });

  final PianoSpanEntity span;

  final Set<int> pressedNotes;
  final Set<int> expectedNotes;
  final Set<int> wrongNotes;
  final Map<int, String> fingers;
  final Map<int, Color> noteColors;
  final List<String> noteNames;
  final Color accent;
  final Color expected;
  final Color wrong;

  @override
  void paint(Canvas canvas, Size size) {
    final layout = PianoKeyLayout(size, span: span);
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

      canvas.drawRRect(shape, Paint()..color = _whiteKeyColor(note));

      canvas.drawRRect(shape, outline);

      if (note % 12 == 0) {
        _paintOctaveLabel(canvas, rect, note);
      }

      _paintFinger(canvas, rect, note, const Color(0xFF17171B));
    }

    for (final note in layout.blackNotes) {
      final shape = RRect.fromRectAndCorners(
        layout.blackRect(note),
        bottomLeft: radius,
        bottomRight: radius,
      );

      canvas.drawRRect(shape, Paint()..color = _blackKeyColor(note));
      _paintFinger(canvas, layout.blackRect(note), note, Colors.white);
    }
  }

  Color _whiteKeyColor(int note) {
    if (wrongNotes.contains(note)) {
      return Color.lerp(Colors.white, wrong, 0.7)!;
    }

    if (pressedNotes.contains(note)) {
      return Color.lerp(Colors.white, noteColors[note] ?? accent, 0.65)!;
    }

    if (expectedNotes.contains(note)) {
      return Color.lerp(Colors.white, expected, 0.45)!;
    }

    return const Color(0xFFF7F5F0);
  }

  Color _blackKeyColor(int note) {
    if (wrongNotes.contains(note)) {
      return wrong;
    }

    if (pressedNotes.contains(note)) {
      return noteColors[note] ?? accent;
    }

    if (expectedNotes.contains(note)) {
      return Color.lerp(const Color(0xFF17171B), expected, 0.7)!;
    }

    return const Color(0xFF17171B);
  }

  void _paintFinger(Canvas canvas, Rect keyRect, int note, Color color) {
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
          fontSize: (keyRect.width * 0.7).clamp(9.0, 18.0),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    label.paint(
      canvas,
      Offset(
        keyRect.center.dx - label.width / 2,
        keyRect.bottom - keyRect.height * 0.38 - label.height / 2,
      ),
    );
  }

  void _paintOctaveLabel(Canvas canvas, Rect keyRect, int note) {
    final label = TextPainter(
      text: TextSpan(
        text: NoteNameEntity(note).named(noteNames),
        style: TextStyle(
          color: const Color(0xFF8A8A92),
          fontSize: (keyRect.width * 0.42).clamp(7.0, 12.0),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    label.paint(
      canvas,
      Offset(
        keyRect.center.dx - label.width / 2,
        keyRect.bottom - label.height - 6,
      ),
    );
  }

  @override
  bool shouldRepaint(PianoKeyboardPainter old) =>
      old.span != span ||
      old.accent != accent ||
      old.expected != expected ||
      old.wrong != wrong ||
      !setEquals(old.wrongNotes, wrongNotes) ||
      !mapEquals(old.fingers, fingers) ||
      !mapEquals(old.noteColors, noteColors) ||
      !setEquals(old.pressedNotes, pressedNotes) ||
      !setEquals(old.expectedNotes, expectedNotes) ||
      !listEquals(old.noteNames, noteNames);
}
