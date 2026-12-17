import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../domain/dto/entities/instrument_view/bowed_strings_entity.dart';
import '../../../../domain/dto/entities/instrument_view/violin_position_entity.dart';

class ViolinLayout {
  const ViolinLayout(
    this.size, {
    this.zoom = 1.3,
    this.labels = 28,
    this.nut = 26,
    this.margin = 8,
    this.strings = BowedStringsEntity.violin,
  });

  final double zoom;
  final double labels;
  final double nut;
  final double margin;
  final BowedStringsEntity strings;

  double get _scaleLength => strings.scaleLength;
  double get _boardLength => strings.boardLength;
  double get _boardAtNut => strings.boardAtNut;
  double get _boardAtEnd => strings.boardAtEnd;
  double get _spreadAtNut => strings.spreadAtNut;
  double get _spreadAtBridge => strings.spreadAtBridge;

  final Size size;

  /// At the violin's scale whatever is drawn, so a larger instrument looks
  /// larger.
  double get _scale => math.max(
    0,
    math.min(
      (size.height - nut - margin) /
          BowedStringsEntity.violin.boardLength *
          zoom,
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
    final isOnFingerboard = (Offset.zero & size).contains(position);

    if (isOnFingerboard == false) {
      return null;
    }

    var nearestTape = 0;

    for (var tape = 1; tape < ViolinPositionEntity.tapes.length; tape++) {
      if ((position.dy - tapeY(tape)).abs() <
          (position.dy - tapeY(nearestTape)).abs()) {
        nearestTape = tape;
      }
    }

    final y = math.max(nut, tapeY(nearestTape));
    var nearestString = 0;

    for (var string = 1; string < 4; string++) {
      if ((position.dx - stringX(string, y: y)).abs() <
          (position.dx - stringX(nearestString, y: y)).abs()) {
        nearestString = string;
      }
    }

    return strings.openStrings[nearestString] + nearestTape;
  }
}
