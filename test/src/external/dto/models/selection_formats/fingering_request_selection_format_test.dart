import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sheet_selection_entity.dart';
import 'package:vaibe_piano/src/domain/dto/entities/song_entity.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_score_model.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_text_model.dart';
import 'package:vaibe_piano/src/external/dto/models/selection_formats/fingering_request_selection_format.dart';
import 'package:vaibe_piano/src/external/dto/models/selection_formats/text_selection_format.dart';

import '../../../../fixtures/song_fixture.dart';

void main() {
  const selection = SheetSelectionEntity(from: 0, until: 4, parts: {'piano'});

  test(
    'given a bar selected '
    'when fingering is asked for '
    'then the text comes first and its own example reads back as fingering',
    () {
      final song = songFixture();
      final request = const FingeringRequestSelectionFormat(
        TextSelectionFormat(),
      ).write(song, selection);

      expect(
        request,
        startsWith(const TextSelectionFormat().write(song, selection)),
      );
      final example = request.substring(request.lastIndexOf('FINGERING'));
      // All three example lines are read as fingering; only the first
      // (RH C4) is a note of the fixture.
      final read = FingeringTextModel.parse(example, song.score);
      expect(read.notes, 1);
      expect(read.unmatched, 2);
    },
  );

  test(
    'given fingering on a chord '
    'when the bar is written as text '
    'then its fingers follow it, lowest note first',
    () {
      final song = songFixture();
      final chord = song.score.staves[0].measures[0][2].notes;
      final fingered = SongEntity(
        title: song.title,
        timing: song.timing,
        score: FingeringScoreModel.apply(song.score, {
          FingeringScoreModel.key(0, 2, chord[0]): '2',
          FingeringScoreModel.key(0, 2, chord[1]): '4',
        }),
      );

      expect(
        const TextSelectionFormat().write(fingered, selection),
        contains(
          'beat 3: chord E4 + G4, half note, tied into the next note, '
          'fingers 2 4\n',
        ),
      );
    },
  );
}
