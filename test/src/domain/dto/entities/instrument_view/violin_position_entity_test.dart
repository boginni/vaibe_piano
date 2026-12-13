import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/bowed_strings_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/violin_position_entity.dart';

void main() {
  String? where(int note) => switch (ViolinPositionEntity.of(note)) {
    final p? => '${'GDAE'[p.string]} ${p.label}',
    null => null,
  };

  test('given notes across first position '
      'when placed on the violin '
      'then each goes on the highest string that reaches it, on its tape', () {
    expect(
      {
        for (final note in [55, 56, 57, 60, 61, 62, 68, 69, 71, 76, 83, 84])
          note: where(note),
      },
      {
        55: 'G 0',
        56: 'G L1',
        57: 'G 1',
        60: 'G 3',
        61: 'G L4',
        62: 'D 0',
        68: 'D L4',
        69: 'A 0',
        71: 'A 1',
        76: 'E 0',
        83: 'E 4',
        84: 'E H4',
      },
    );
  });

  test('given notes below the G string or past the high fourth finger '
      'when placed '
      'then they have no place in first position', () {
    expect(where(54), isNull);
    expect(where(85), isNull);
  });

  test('given notes in first position '
      'when placed on the viola '
      'then they go on its C G D A strings, a fifth below the violin', () {
    String? onViola(int note) => switch (ViolinPositionEntity.of(
      note,
      strings: BowedStringsEntity.viola,
    )) {
      final p? => '${'CGDA'[p.string]} ${p.label}',
      null => null,
    };

    expect(
      {
        for (final note in [47, 48, 52, 55, 69, 76, 77, 78])
          note: onViola(note),
      },
      {
        47: null,
        48: 'C 0',
        52: 'C 2',
        55: 'G 0',
        69: 'A 0',
        76: 'A 4',
        77: 'A H4',
        78: null,
      },
    );
  });

  test('given the viola '
      'when compared with the violin '
      'then it is at least 15% larger every way', () {
    const viola = BowedStringsEntity.viola;
    const violin = BowedStringsEntity.violin;
    for (final (a, b) in [
      (viola.scaleLength, violin.scaleLength),
      (viola.boardLength, violin.boardLength),
      (viola.boardAtNut, violin.boardAtNut),
      (viola.boardAtEnd, violin.boardAtEnd),
      (viola.spreadAtNut, violin.spreadAtNut),
      (viola.spreadAtBridge, violin.spreadAtBridge),
    ]) {
      expect(a / b, greaterThanOrEqualTo(1.15));
    }
    expect(viola.sizeToViolin, greaterThanOrEqualTo(1.15));
  });
}
