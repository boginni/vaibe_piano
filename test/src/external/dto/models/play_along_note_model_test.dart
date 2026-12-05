import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/dto/models/play_along_note_model.dart';

import '../../../fixtures/song_fixture.dart';

void main() {
  test(
    'given a grand staff with a chord tied over the bar line '
    'when its notes to hear are made '
    'then each sounds from its strike to the end of its ties, drums left out',
    () {
      final notes = PlayAlongNoteModel.fromScore(
        songFixture().score,
        parts: {'piano', 'drums'},
      );

      expect(
        {for (final n in notes) n.note: (n.start, n.end)},
        {
          60: (0.0, 1.0),
          48: (0.0, 4.0),
          62: (1.0, 2.0),
          64: (2.0, 6.0),
          67: (2.0, 6.0),
          43: (4.0, 6.0),
        },
      );
      expect([for (final n in notes) n.start], [0, 0, 1, 2, 2, 4]);
    },
  );

  test(
    'given a grand staff and a drum part '
    'when its notes are listed '
    'then each says which hand plays it',
    () {
      final notes = PlayAlongNoteModel.fromScore(
        songFixture().score,
        parts: {'piano'},
      );

      final c4 = notes.firstWhere((n) => n.note == 60);
      final c3 = notes.firstWhere((n) => n.note == 48);
      expect((c4.right, c4.left), (true, false));
      expect((c3.right, c3.left), (false, true));
    },
  );
}
