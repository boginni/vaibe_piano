import 'package:flutter_test/flutter_test.dart';
import 'package:sheet_music/sheet_music.dart';
import 'package:vaibe_piano/src/external/dto/models/drum_notation_model.dart';
import 'package:vaibe_piano/src/external/dto/models/midi_file/midi_song_model.dart';

import '../../../../fixtures/midi_file_fixture.dart';

List<ScoreNoteEntity> _notes(ScoreStaffEntity staff) => [
  for (final bar in staff.measures)
    for (final element in bar)
      for (final note in element.notes)
        if (!note.tiedFromBefore) note,
];

void main() {
  test('given a titled conductor track, a piano across middle C and drums '
      'when the file is read as a song '
      'then the piano has two staves, the drums a percussion one, '
      'the title, tempo, bars and programs come from the file', () {
    final song = MidiSongModel(
      midiFileFixture([
        [
          midiTextFixture(0, 0x03, 'Minuet in G'),
          [0, 0xFF, 0x51, 3, 0x07, 0xA1, 0x20],
          [0, 0xFF, 0x58, 4, 3, 2, 24, 8],
        ],
        [
          [0, 0xC0, 0],
          [0, 0x90, 67, 90],
          [0, 0x90, 43, 90],
          [480, 0x80, 67, 0],
          [0, 0x90, 72, 90],
          [480, 0x80, 72, 0],
          [0, 0x80, 43, 0],
          [0, 0x90, 48, 90],
          [960, 0x80, 48, 0],
        ],
        [
          [0, 0x99, 36, 100],
          [60, 0x89, 36, 0],
          [420, 0x99, 42, 100],
          [60, 0x89, 42, 0],
        ],
      ]),
      fileName: 'minuet.mid',
    ).entity;

    expect(song.title, 'Minuet in G');
    expect(song.timing.bpm, 120);
    expect(song.score.beatsPerBar, 3);
    expect(song.score.bars, 2);
    expect(song.parts, ['P1', 'P2']);
    expect(song.partName('P1'), 'Acoustic Grand Piano');
    expect(song.programs, {'P1': 0});
    expect(song.isTwoHanded('P1'), isTrue);
    expect(song.percussionParts, {'P2'});
    expect(song.score.staves.map((staff) => staff.clef), [
      ClefEnum.treble,
      ClefEnum.bass,
      ClefEnum.percussion,
    ]);
    expect(
      _notes(song.score.staves[2]).map(
        (note) => DrumNotationModel(note).midiNote,
      ),
      [36, 42],
    );
  });

  test('given a piece in F major played slightly early '
      'when it is read as a song '
      'then the black key is spelt B flat and the notes are on the beat', () {
    final song = MidiSongModel(
      midiFileFixture([
        [
          [0, 0xFF, 0x59, 2, 0xFF, 0],
          [0, 0x90, 70, 90],
          [470, 0x80, 70, 0],
          [0, 0x90, 72, 90],
          [480, 0x80, 72, 0],
        ],
      ]),
      fileName: 'a_tune.mid',
    ).entity;
    final elements = song.score.staves.single.measures.first;

    expect(song.title, 'a tune');
    expect(song.score.sharps, -1);
    expect(elements.first.notes.single.step, 6);
    expect(elements.first.notes.single.alter, -1);
    expect(elements.first.notes.single.accidental, '');
    expect(elements[1].start, 1);
  });

  test('given a file with no notes '
      'when it is read as a song '
      'then it says so', () {
    expect(
      () => MidiSongModel(
        midiFileFixture([
          [midiTextFixture(0, 0x03, 'Empty')],
        ]),
        fileName: 'empty.mid',
      ).entity,
      throwsFormatException,
    );
  });
}
