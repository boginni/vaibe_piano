import 'package:sheet_music/sheet_music.dart';

/// Where a drum is written on a percussion staff, read the way most scores
/// write a drum kit (MuseScore's, music21's): a position and its head give the
/// General MIDI drum it sounds. Anything else sounds as a snare, or a closed
/// hi-hat with a cross head.
class DrumNotationModel {
  const DrumNotationModel(this.note);

  final ScoreNoteEntity note;

  int get midiNote {
    final position = '${'CDEFGAB'[note.step]}${note.octave}';

    return note.cross
        ? switch (position) {
            'D4' => 44,
            'C5' => 37,
            'F5' => 51,
            'A5' => 49,
            'B5' => 57,
            _ => 42,
          }
        : switch (position) {
            'E4' => 35,
            'F4' => 36,
            'G4' => 41,
            'A4' => 43,
            'B4' => 45,
            'D5' => 47,
            'E5' => 48,
            'F5' => 50,
            _ => 38,
          };
  }
}
