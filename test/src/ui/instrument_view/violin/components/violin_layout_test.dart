import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/violin_position_entity.dart';
import 'package:vaibe_piano/src/ui/instrument_view/violin/components/violin_layout.dart';

void main() {
  test('given a tall, narrow fingerboard '
      'when the tapes are laid out '
      'then they sit where a real string is stopped, and first position '
      'fits while the empty end of the board runs off the bottom', () {
    const layout = ViolinLayout(Size(180, 800));
    final nut = layout.nut;
    double down(int tape) => layout.tapeY(tape) - nut;

    expect(down(7) / (layout.boardBottom - nut), closeTo(328 / 270 / 3, 0.01));
    expect(down(2) - down(1), lessThan(down(1)));
    expect(
      down(1) / down(8),
      closeTo((1 - math.pow(2, -1 / 12)) / (1 - math.pow(2, -8 / 12)), 1e-9),
    );
    expect(layout.tapeY(8), lessThan(800));
    expect(layout.boardBottom, greaterThan(800));
  });

  test('given the fingerboard '
      'when each note of first position is pressed where it is drawn '
      'then that note is found, the strings closer together at the nut', () {
    const layout = ViolinLayout(Size(180, 800));

    for (var note = 55; note <= 84; note++) {
      final position = ViolinPositionEntity.of(note)!;
      final y = math.max(layout.nut, layout.tapeY(position.tape));
      final at = Offset(layout.stringX(position.string, y: y), y);
      expect(layout.noteAt(at), note, reason: '$position');
    }
    expect(
      layout.stringX(3) - layout.stringX(0),
      lessThan(layout.stringX(3, y: 400) - layout.stringX(0, y: 400)),
    );
  });
}
