import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/dto/models/midi_file/midi_file_reader_model.dart';

import '../../../../fixtures/midi_file_fixture.dart';

void main() {
  test('given a conductor track and a piano track '
      'when the file is read '
      'then the tempo, signatures, names and notes are there, '
      'a note-on of no velocity ending a note', () {
    final content = MidiFileReaderModel(
      midiFileFixture([
        [
          midiTextFixture(0, 0x03, 'Minuet'),
          [0, 0xFF, 0x51, 3, 0x09, 0x27, 0xC0],
          [0, 0xFF, 0x58, 4, 3, 2, 24, 8],
          [0, 0xFF, 0x59, 2, 0xFF, 0],
        ],
        [
          midiTextFixture(0, 0x03, 'Piano'),
          [0, 0xC0, 5],
          [0, 0x90, 60, 90],
          [480, 0x90, 60, 0],
          [0, 64, 80],
          [240, 0x80, 64, 0],
        ],
      ]),
    ).content;

    expect(content.ticksPerQuarter, 480);
    expect(content.microsecondsPerQuarter, 600000);
    expect(content.beats, 3);
    expect(content.beatType, 4);
    expect(content.fifths, -1);
    expect(content.trackNames, ['Minuet', 'Piano']);
    expect(
      content.notes.map(
        (note) => [
          note.track,
          note.key,
          note.startTick,
          note.endTick,
          note.program,
        ],
      ),
      [
        [1, 60, 0, 480, 5],
        [1, 64, 480, 720, 5],
      ],
    );
  });

  test('given a note never let go and one struck twice '
      'when the file is read '
      'then the first struck ends first and the open one at the track end', () {
    final content = MidiFileReaderModel(
      midiFileFixture([
        [
          [0, 0x90, 60, 90],
          [100, 0x90, 60, 90],
          [100, 0x80, 60, 0],
          [100, 0x80, 60, 0],
          [0, 0x90, 67, 90],
          [300, 0xB0, 64, 127],
        ],
      ]),
    ).content;

    expect(
      content.notes.map((note) => [note.key, note.startTick, note.endTick]),
      [
        [60, 0, 200],
        [60, 100, 300],
        [67, 300, 600],
      ],
    );
  });

  test('given bytes that are no MIDI file '
      'when they are read '
      'then it says so', () {
    expect(
      () => MidiFileReaderModel(Uint8List.fromList(List.filled(20, 1))).content,
      throwsFormatException,
    );
  });
}
