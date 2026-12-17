import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/instrument_view/piano_key_entity.dart';
import '../../../../domain/dto/entities/instrument_view/piano_span_entity.dart';

/// Where each key of the span is: its white keys share the width.
class PianoKeyLayout {
  PianoKeyLayout(
    this.size, {
    this.span = PianoSpanEntity.full,
    this.blackWidthRatio = 0.62,
    this.blackHeightRatio = 0.63,
  });

  final Size size;
  final PianoSpanEntity span;
  final double blackWidthRatio;
  final double blackHeightRatio;

  late final List<int> whiteNotes = span.whiteNotes;

  late final List<int> blackNotes = List.generate(
    span.highest - span.lowest + 1,
    (index) => span.lowest + index,
  ).where((note) => PianoKeyEntity(note).isBlack).toList();

  double get whiteWidth => size.width / whiteNotes.length;

  Rect whiteRect(int note) {
    final index = whiteNotes.indexOf(note);

    return Rect.fromLTWH(index * whiteWidth, 0, whiteWidth, size.height);
  }

  Rect blackRect(int note) {
    final boundary = (whiteNotes.indexOf(note - 1) + 1) * whiteWidth;

    final width = whiteWidth * blackWidthRatio;

    return Rect.fromLTWH(
      boundary - width / 2,
      0,
      width,
      size.height * blackHeightRatio,
    );
  }

  Rect keyRect(int note) =>
      PianoKeyEntity(note).isBlack ? blackRect(note) : whiteRect(note);

  int? noteAt(Offset position) {
    final isOnKeyboard = (Offset.zero & size).contains(position);

    if (isOnKeyboard == false) {
      return null;
    }

    for (final note in blackNotes) {
      if (blackRect(note).contains(position)) {
        return note;
      }
    }

    final index = (position.dx / whiteWidth).floor();

    return whiteNotes[index.clamp(0, whiteNotes.length - 1)];
  }
}
