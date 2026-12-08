import 'package:flutter/material.dart';

import '../../../domain/dto/entities/piano_range.dart';

// Where each key of an 88-key keyboard is in `size`: what the keyboard
// draws, and what lines up with it (notes falling onto the keys).
class PianoKeyLayout {
  PianoKeyLayout(this.size);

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

  double get whiteWidth => size.width / _whiteCount;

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

  Rect keyRect(int note) =>
      PianoRange.isBlack(note) ? blackRect(note) : whiteRect(note);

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
