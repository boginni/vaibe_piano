import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/note_name.dart';

void main() {
  const solfege = ['Do', 'Re', 'Mi', 'Fa', 'Sol', 'La', 'Si'];
  const letters = ['C', 'D', 'E', 'F', 'G', 'A', 'B'];

  test('given the seven names of a naming '
      'when a note is named '
      'then it is its natural, sharp when black, and its octave', () {
    expect(NoteName.named(60, solfege), 'Do4');
    expect(NoteName.named(61, solfege), 'Do♯4');
    expect(NoteName.named(64, solfege), 'Mi4');
    expect(NoteName.named(65, solfege), 'Fa4');
    expect(NoteName.named(70, solfege), 'La♯4');
    expect(NoteName.named(71, solfege), 'Si4');
    expect(NoteName.named(21, solfege), 'La0');
  });

  test('given the letters '
      'when every note is named '
      'then it is named as the letter names it', () {
    for (var note = 21; note <= 108; note++) {
      expect(NoteName.named(note, letters), NoteName.letter(note));
    }
  });

  test('given a violin string '
      'when it is named without its octave '
      'then the strings read G D A E, or Sol Re La Mi', () {
    const strings = [55, 62, 69, 76];
    expect(strings.map((n) => NoteName.pitchName(n, letters)), [
      'G',
      'D',
      'A',
      'E',
    ]);
    expect(strings.map((n) => NoteName.pitchName(n, solfege)), [
      'Sol',
      'Re',
      'La',
      'Mi',
    ]);
  });
}
