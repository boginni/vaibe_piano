import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/play_along/sheet_selection_entity.dart';
import 'package:vaibe_piano/src/external/dto/models/selection_formats/text_selection_format.dart';

import '../../../../fixtures/song_fixture.dart';

void main() {
  test(
    'given the whole fixture selected '
    'when it is written as text '
    'then each bar lists the notes of each hand, with beat, length and ties',
    () {
      final text = const TextSelectionFormat().write(
        songFixture(),
        const SheetSelectionEntity(
          from: 0,
          until: 8,
          parts: {'piano', 'drums'},
        ),
      );

      expect(
        text,
        'Fixture: bars 1 to 2 (bar 1 beat 1 up to, not including, '
        'bar 3 beat 1)\n'
        'Key signature: no sharps or flats (C major or A minor). '
        '4 quarter-note beats a bar, 120 quarter notes a minute.\n'
        'Notes are named with their octave (C4 is middle C). Beats count from '
        '1 in each bar; a beat of 2.5 is halfway through beat 2.\n'
        '\n'
        'Bar 1\n'
        '  Piano right hand (treble clef):\n'
        '    beat 1: C4, quarter note\n'
        '    beat 2: D4, quarter note\n'
        '    beat 3: chord E4 + G4, half note, tied into the next note\n'
        '  Piano left hand (bass clef):\n'
        '    beat 1: C3, whole note\n'
        '\n'
        'Bar 2\n'
        '  Piano right hand (treble clef):\n'
        '    beat 1: chord E4 + G4, half note, '
        'held on from before (not struck again)\n'
        '    beat 3: half-note rest\n'
        '  Piano left hand (bass clef):\n'
        '    beat 1: G2, half note\n'
        '    beat 3: half-note rest\n',
      );
    },
  );

  test(
    'given a loop from the second beat to the end of the first bar '
    'when it is written as text '
    'then only its notes are listed, the next bar left out',
    () {
      final text = const TextSelectionFormat().write(
        songFixture(),
        const SheetSelectionEntity(from: 1, until: 4, parts: {'piano'}),
      );

      expect(text, startsWith('Fixture: bar 1 (bar 1 beat 2 up to'));
      expect(text, contains('Right hand (treble clef):\n    beat 2: D4'));
      expect(text, isNot(contains('C4,')));
      expect(text, isNot(contains('Bar 2')));
      expect(text, isNot(contains('Left hand')));
    },
  );
}
