import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/instrument_view/violin_position.dart';

class ViolinLayout {
  const ViolinLayout(
    this.size, {
    this.zoom = 1.3,
    this.labels = 28,
    this.nut = 26,
    this.margin = 8,
  });

  final double zoom;
  final double labels;
  final double nut;
  final double margin;

  static const double _scaleLength = 328;
  static const double _boardLength = 270;
  static const double _boardAtNut = 24;
  static const double _boardAtEnd = 42;

  static const double _spreadAtNut = 16.5;
  static const double _spreadAtBridge = 34;

  final Size size;

  double get _scale => math.max(
    0,
    math.min(
      (size.height - nut - margin) / _boardLength * zoom,
      (size.width - labels - margin) / _boardAtEnd,
    ),
  );

  double get _centerX => labels + (size.width - labels) / 2;

  double get boardBottom => nut + _boardLength * _scale;

  double _millimetresDown(double y) => (y - nut) / math.max(_scale, 1e-9);

  double boardHalfWidth(double y) {
    final along = (_millimetresDown(y) / _boardLength).clamp(0.0, 1.0);
    return (_boardAtNut + (_boardAtEnd - _boardAtNut) * along) / 2 * _scale;
  }

  double stringX(int string, {double? y}) {
    final along = (_millimetresDown(y ?? nut) / _scaleLength).clamp(0.0, 1.0);
    final spread =
        (_spreadAtNut + (_spreadAtBridge - _spreadAtNut) * along) * _scale;
    return _centerX + spread * (string / 3 - 0.5);
  }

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
