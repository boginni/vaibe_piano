import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/external/dto/models/drum_notation_model.dart';

ScoreNoteEntity _drum(int step, int octave, {bool cross = false}) =>
    ScoreNoteEntity(
      step: step,
      octave: octave,
      alter: 0,
      accidental: '',
      tie: TieEnum.none,
      cross: cross,
    );

void main() {
  test(
    'given a drum kit written as most scores write it '
    'when each position is read '
    'then it sounds the General MIDI drum written there',
    () {
      expect(DrumNotationModel(_drum(3, 4)).midiNote, 36);
      expect(DrumNotationModel(_drum(0, 5)).midiNote, 38);
      expect(DrumNotationModel(_drum(2, 5)).midiNote, 48);
      expect(DrumNotationModel(_drum(5, 4)).midiNote, 43);
      expect(DrumNotationModel(_drum(4, 5, cross: true)).midiNote, 42);
      expect(DrumNotationModel(_drum(5, 5, cross: true)).midiNote, 49);
      expect(DrumNotationModel(_drum(3, 5, cross: true)).midiNote, 51);
      expect(DrumNotationModel(_drum(1, 4, cross: true)).midiNote, 44);
    },
  );

  test(
    'given a drum written where no drum is usually written '
    'when it is read '
    'then it sounds as a snare, or a closed hi-hat with a cross head',
    () {
      expect(DrumNotationModel(_drum(0, 3)).midiNote, 38);
      expect(DrumNotationModel(_drum(0, 3, cross: true)).midiNote, 42);
    },
  );
}
