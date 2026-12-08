import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/fingering_request_mode_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sheet_selection_entity.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_answer_model.dart';
import 'package:vaibe_piano/src/external/dto/models/fingering/fingering_request_model.dart';

import '../../../../fixtures/song_fixture.dart';

void main() {
  // RH 1.1: C4 / 1.2: D4 / 1.3: E4+G4(2); LH 1.1: C3(4) / 2.1: G2(2).
  FingeringRequestModel request(FingeringRequestModeEnum mode) =>
      FingeringRequestModel.fromSong(
        '/a.mxl',
        songFixture(),
        const SheetSelectionEntity(from: 0, until: 8, parts: {'piano'}),
        right: true,
        left: true,
        mode: mode,
        explain: true,
      );

  final normal = request(FingeringRequestModeEnum.normal);
  final safe = request(FingeringRequestModeEnum.safe);

  test(
    'given an explanation, then every line answered in normal mode '
    'when it is checked '
    'then every note gets its finger, chords lowest first',
    () {
      final answer = FingeringAnswerModel.check('''
Keep the thumb on C4; RH 1.1: 5 is how not to do it.

FINGERING
RH 1.1: 1
RH 1.2: 2
RH 1.3: 3+5
LH 1.1: 5
LH 2.1: 1
''', normal);

      expect(answer.failed, isEmpty);
      expect(answer.found, 5);
      expect(answer.fingers.values, ['1', '2', '3', '5', '5', '1']);
    },
  );

  test(
    'given a line missing, one item short, a chord one finger short '
    'and a 6 '
    'when it is checked '
    'then only the line that passes every check gives fingers',
    () {
      final answer = FingeringAnswerModel.check('''
FINGERING
RH 1.1: 1 2
RH 1.2: 2
RH 1.3: 3
LH 1.1: 6
''', normal);

      expect(
        [for (final l in answer.failed) l.answerKey],
        [
          'RH 1.1',
          'RH 1.3',
          'LH 1.1',
          'LH 2.1',
        ],
      );
      expect(answer.fingers.values, ['2']);
      expect(answer.found, 4);
    },
  );

  test(
    'given an answer in safe mode with one note that is not the input one '
    'when it is checked '
    'then that line fails, and sharps or flats written either way pass',
    () {
      final answer = FingeringAnswerModel.check('''
FINGERING
RH 1.1: C4=1
RH 1.2: E4=2
RH 1.3: E4+G4=2+4
LH 1.1: B#2=5
LH 2.1: G2=1
''', safe);

      expect([for (final l in answer.failed) l.answerKey], ['RH 1.2']);
      expect(answer.notes, 5);
    },
  );

  test(
    'given a line answered twice '
    'when it is checked '
    'then it fails, even when both answers agree',
    () {
      final answer = FingeringAnswerModel.check('''
FINGERING
RH 1.1: 1
RH 1.1: 1
RH 1.2: 2
''', normal);

      expect(answer.failed.first.answerKey, 'RH 1.1');
      expect(answer.fingers.values, ['2']);
    },
  );
}
