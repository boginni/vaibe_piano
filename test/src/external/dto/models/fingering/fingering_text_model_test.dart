import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_score_model.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_text_model.dart';

import '../../../../fixtures/song_fixture.dart';

void main() {
  final score = songFixture().score;
  String key(
    int staff,
    double quarters,
    int element,
    int note,
  ) => FingeringScoreModel.key(
    staff,
    quarters,
    score.staves[staff].measures[(quarters / 4).floor()][element].notes[note],
  );

  test(
    'given a chat answer with an explanation, a code block and a sign-off '
    'when it is read '
    'then only the lines after FINGERING give fingers, chords lowest first',
    () {
      final read = FingeringTextModel.parse('''
Start with the thumb on C4: RH bar 1 beat 1 C4: 5 is wrong, ignore it.

**FINGERING**
```
RH bar 1 beat 1 C4: 1
- RH bar 1, beat 2 D4: 2
RH bar 1 beat 3 E4+G4: 3 5
LH bar 1 beat 1 C3: 5
LH bar 2 beat 1 G2: 1
```
Good luck!
''', score);

      expect(read.fingers, {
        key(0, 0, 0, 0): '1',
        key(0, 1, 1, 0): '2',
        key(0, 2, 2, 0): '3',
        key(0, 2, 2, 1): '5',
        key(1, 0, 0, 0): '5',
        key(1, 4, 0, 0): '1',
      });
      expect(read.notes, 6);
      expect(read.unmatched, 0);
    },
  );

  test(
    'given lines with the wrong hand, a missing note, too few fingers '
    'and a sharp written in ASCII '
    'when they are read '
    'then each counts as unmatched and gives no finger',
    () {
      final read = FingeringTextModel.parse('''
FINGERING
RH bar 1 beat 1 C3: 1
LH bar 1 beat 2 F4: 2
RH bar 1 beat 3 E4+G4: 3
RH bar 1 beat 2 C#4: 2
rh bar 1 beat 1 c4: 1
''', score);

      expect(read.unmatched, 4);
      expect(read.fingers, {key(0, 0, 0, 0): '1'});
    },
  );
}
