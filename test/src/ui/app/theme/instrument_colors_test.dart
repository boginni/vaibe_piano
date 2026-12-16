import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/note_hand_enum.dart';
import 'package:vaibe_piano/src/ui/app/theme/instrument_colors.dart';

void main() {
  test('given an instrument on two staves '
      'when its hands are colored '
      'then the right is a lighter tint, the left a deeper shade, and a '
      'one-staff part keeps its color', () {
    for (final colors in [InstrumentColors.light, InstrumentColors.dark]) {
      double lightness(NoteHandEnum hand) =>
          HSLColor.fromColor(colors.ofHand(0, hand)).lightness;

      expect(colors.ofHand(0, NoteHandEnum.either), colors.of(0));
      expect(
        lightness(NoteHandEnum.right),
        greaterThan(lightness(NoteHandEnum.either)),
      );
      expect(
        lightness(NoteHandEnum.left),
        lessThan(lightness(NoteHandEnum.either)),
      );
    }
  });
}
