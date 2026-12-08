import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/instrument_view/violin_position.dart';

void main() {
  String? where(int note) => switch (ViolinPosition.of(note)) {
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
}
