import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/note_name_entity.dart';

void main() {
  const solfege = ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'];
  const letters = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];

  test('given the seven names of a naming '
      'when a note is named '
      'then it is its natural, sharp when black, and its octave', () {
    expect(const NoteNameEntity(60).named(solfege), 'Do4');
    expect(const NoteNameEntity(61).named(solfege), 'Do♯4');
    expect(const NoteNameEntity(64).named(solfege), 'Mi4');
    expect(const NoteNameEntity(65).named(solfege), 'Fa4');
    expect(const NoteNameEntity(70).named(solfege), 'La♯4');
    expect(const NoteNameEntity(71).named(solfege), 'Si4');
    expect(const NoteNameEntity(21).named(solfege), 'La0');
  });

  test('given the letters '
      'when every note is named '
      'then it is named as the letter names it', () {
    for (var note = 21; note <= 108; note++) {
      expect(NoteNameEntity(note).named(letters), NoteNameEntity(note).letter);
    }
  });

  test('given a violin string '
      'when it is named without its octave '
      'then the strings read G D A E, or Sol Re La Mi', () {
    const strings = [55, 62, 69, 76];
    expect(strings.map((n) => NoteNameEntity(n).pitchName(letters)), [
      'G',
      'D',
      'A',
      'E',
    ]);
    expect(strings.map((n) => NoteNameEntity(n).pitchName(solfege)), [
      'Sol',
      'Re',
      'La',
      'Mi',
    ]);
  });
}
