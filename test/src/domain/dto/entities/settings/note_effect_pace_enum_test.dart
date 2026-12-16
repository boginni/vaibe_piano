import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/settings/note_effect_pace_enum.dart';

void main() {
  test('given every note alike '
      'when the effects move '
      'then all move at one pace', () {
    const pace = NoteEffectPaceEnum.together;

    expect([21, 60, 108].map(pace.rateOf), [1, 1, 1]);
  });

  test('given the pace by pitch '
      'when the effects move '
      'then middle C keeps its pace, an octave and a half up is twice as '
      'quick, and neighbours start their cycles far apart', () {
    const pace = NoteEffectPaceEnum.pitch;

    expect(pace.rateOf(60), 1);
    expect(pace.rateOf(78), closeTo(2, 1e-9));
    expect(pace.rateOf(42), closeTo(0.5, 1e-9));
    expect(pace.rateOf(21), lessThan(pace.rateOf(108)));
    expect((pace.seedOf(60) - pace.seedOf(61)).abs(), greaterThan(0.2));
    expect(
      [for (var note = 21; note <= 108; note++) pace.seedOf(note)],
      everyElement(inInclusiveRange(0, 1)),
    );
  });
}
