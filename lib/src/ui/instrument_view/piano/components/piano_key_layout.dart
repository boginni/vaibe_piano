import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/instrument_view/piano_key_entity.dart';

class PianoKeyLayout {
  PianoKeyLayout(this.size);

  static const double _blackWidthRatio = 0.62;
  static const double _blackHeightRatio = 0.63;

  static final List<int> _whiteNotes = [
    for (
      var note = PianoKeyEntity.lowest;
      note <= PianoKeyEntity.highest;
      note++
    )
      if (!PianoKeyEntity(note).isBlack) note,
  ];
  static final List<int> blackNotes = [
    for (
      var note = PianoKeyEntity.lowest;
      note <= PianoKeyEntity.highest;
      note++
    )
      if (PianoKeyEntity(note).isBlack) note,
  ];
  static final int _whiteCount = _whiteNotes.length;

  final Size size;

  double get whiteWidth => size.width / _whiteCount;

  List<int> get whiteNotes => _whiteNotes;

  Rect whiteRect(int note) {
    final index = _whiteNotes.indexOf(note);

    return Rect.fromLTWH(index * whiteWidth, 0, whiteWidth, size.height);
  }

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
      PianoKeyEntity(note).isBlack ? blackRect(note) : whiteRect(note);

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
