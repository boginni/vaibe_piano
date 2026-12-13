import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/dto/models/music_xml/note_values.dart';
import 'package:vaibe_piano/src/external/dto/models/note_value_record.dart';

void main() {
  test(
    'given a length one note can draw '
    'when it is split '
    'then it stays one note',
    () {
      expect(NoteValues.split(1.5), [
        const NoteValueRecord(quarters: 1.5, type: 'quarter', dots: 1),
      ]);
    },
  );

  test(
    'given a length no single note draws '
    'when it is split '
    'then it becomes notes to tie, longest first',
    () {
      expect(NoteValues.split(2.5), [
        const NoteValueRecord(quarters: 2.0, type: 'half', dots: 0),
        const NoteValueRecord(quarters: 0.5, type: 'eighth', dots: 0),
      ]);
    },
  );

  test(
    'given a triplet eighth '
    'when it is split '
    'then it is drawn as one eighth',
    () {
      expect(NoteValues.split(1 / 3), [
        const NoteValueRecord(quarters: 1 / 3, type: 'eighth', dots: 0),
      ]);
    },
  );

  test(
    'given time signatures '
    'when counted in quarter notes '
    'then compound and added beats count right',
    () {
      expect(NoteValues.quartersOfTime('6', '8'), 3);
      expect(NoteValues.quartersOfTime('3+2', '4'), 5);
    },
  );
}
