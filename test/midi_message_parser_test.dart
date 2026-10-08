import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/data/midi/midi_message_parser.dart';
import 'package:vaibe_piano/domain/entities/midi_event.dart';

void main() {
  late MidiMessageParser parser;

  setUp(() => parser = MidiMessageParser());

  test('decodes note on and note off', () {
    final events = parser.parse([0x90, 60, 127, 0x80, 60, 0]);

    expect(events, hasLength(2));
    final on = events[0] as NoteOn;
    expect(on.note, 60);
    expect(on.velocity, 1.0);
    expect((events[1] as NoteOff).note, 60);
  });

  test('treats note on with zero velocity as note off', () {
    expect(parser.parse([0x90, 64, 0]).single, isA<NoteOff>());
  });

  test('supports running status', () {
    final events = parser.parse([0x90, 60, 100, 62, 100, 60, 0]);

    expect(events.map((e) => e.runtimeType), [NoteOn, NoteOn, NoteOff]);
    expect((events[1] as NoteOn).note, 62);
  });

  test('reassembles messages split across chunks', () {
    expect(parser.parse([0x90, 60]), isEmpty);
    expect((parser.parse([90]).single as NoteOn).note, 60);
  });

  test('ignores real-time bytes inside a message', () {
    final events = parser.parse([0x90, 0xFE, 60, 0xF8, 100]);

    expect((events.single as NoteOn).note, 60);
  });

  test('decodes the sustain pedal and ignores other controllers', () {
    final events = parser.parse([0xB0, 64, 127, 64, 0, 7, 100]);

    expect(events, hasLength(2));
    expect((events[0] as SustainPedal).pressed, isTrue);
    expect((events[1] as SustainPedal).pressed, isFalse);
  });

  test('skips sysex and program change data', () {
    final events = parser.parse([0xF0, 1, 2, 3, 0xF7, 0xC0, 5, 0x90, 60, 1]);

    expect((events.single as NoteOn).note, 60);
  });
}
