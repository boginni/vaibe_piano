import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/instrument_view/bowed_strings_entity.dart';
import '../../../../domain/dto/entities/instrument_view/violin_position_entity.dart';
import '../../../../domain/dto/entities/note_name_entity.dart';
import 'violin_layout.dart';

class ViolinFingerboardPainter extends CustomPainter {
  ViolinFingerboardPainter({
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

    for (var tape = 1; tape < ViolinPositionEntity.tapes.length; tape++) {
      final y = layout.tapeY(tape);
      final label = ViolinPositionEntity.tapes[tape];
      final isWholeTone = !label.startsWith('L') && !label.startsWith('H');
      final half = layout.boardHalfWidth(y);

      canvas.drawLine(
        Offset(center - half + 2, y),
        Offset(center + half - 2, y),
        Paint()
          ..color = Colors.white.withValues(alpha: isWholeTone ? 0.85 : 0.3)
          ..strokeWidth = isWholeTone ? 3 : 1.5,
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
        NoteNameEntity(strings.openStrings[string]).pitchName(noteNames),
        Offset(x, 7),
        text,
        12,
      );
    }

    for (final note in expectedNotes.difference(pressedNotes)) {
      final center = _placeOf(layout, note);

      if (center != null) {
        canvas.drawCircle(
          center,
          11,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..color = expected,
        );
      }
    }

    for (final note in pressedNotes) {
      final center = _placeOf(layout, note);
      final position = ViolinPositionEntity.of(note, strings: strings);

      if (center == null || position == null) {
        continue;
      }

      canvas.drawCircle(
        center,
        12,
        Paint()
          ..color = wrongNotes.contains(note)
              ? wrong
              : noteColors[note] ?? accent,
      );

      _paintText(
        canvas,
        position.label,
        center,
        Colors.white,
        11,
        isBold: true,
      );
    }
  }

  Offset? _placeOf(ViolinLayout layout, int note) {
    final position = ViolinPositionEntity.of(note, strings: strings);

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
    String label,
    Offset center,
    Color color,
    double size, {
    bool isBold = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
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
  bool shouldRepaint(ViolinFingerboardPainter old) =>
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
