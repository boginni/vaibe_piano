import '../music_xml/music_xml_note_model.dart';

/// Where a General MIDI drum is written on a percussion staff: the reverse
/// of `DrumNotationModel`, so it sounds again as the drum it was. A drum it
/// has no place for is written as a snare, or with a cross head as a closed
/// hi-hat for a cymbal.
class MidiDrumPositionModel {
  const MidiDrumPositionModel(this.key);

  final int key;

  static const _cymbals = {42, 44, 46, 49, 51, 52, 53, 55, 57, 59};

  MusicXmlNoteModel placed({
    required double onset,
    required double duration,
  }) {
    final position = switch (key) {
      35 => 'E4',
      36 => 'F4',
      41 => 'G4',
      43 => 'A4',
      45 => 'B4',
      47 => 'D5',
      48 => 'E5',
      50 => 'F5',
      44 => 'D4',
      37 => 'C5',
      51 => 'F5',
      49 => 'A5',
      57 => 'B5',
      42 || 46 => 'G5',
      _ when _cymbals.contains(key) => 'G5',
      _ => 'C5',
    };

    return MusicXmlNoteModel(
      staff: 1,
      onset: onset,
      duration: duration,
      step: 'CDEFGAB'.indexOf(position[0]),
      octave: int.parse(position[1]),
      alter: 0,
      cross: _cymbals.contains(key) || key == 37,
    );
  }
}
