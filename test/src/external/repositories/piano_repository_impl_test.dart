import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/external/repositories/piano_repository_impl.dart';

import '../../fakes/fake_keys_datasource.dart';

void main() {
  late FakeKeysDatasource keys;
  late PianoRepositoryImpl piano;

  setUp(() {
    keys = FakeKeysDatasource();
    piano = PianoRepositoryImpl(keys);
  });

  test('given a pressed key '
      'when it is released '
      'then the note stops', () {
    piano.perform(const NoteOn(60, 1));
    piano.perform(const NoteOff(60));

    expect(keys.calls, ['on 60', 'off 60']);
  });

  test('given the pedal is down '
      'when a key is released '
      'then the note rings until the pedal lifts', () {
    piano.perform(const SustainPedal(pressed: true));
    piano.perform(const NoteOn(60, 1));
    piano.perform(const NoteOff(60));
    expect(keys.calls, ['on 60']);

    piano.perform(const SustainPedal(pressed: false));
    expect(keys.calls, ['on 60', 'off 60']);
  });

  test('given a key still held '
      'when the pedal lifts '
      'then the note keeps sounding', () {
    piano.perform(const NoteOn(60, 1));
    piano.perform(const SustainPedal(pressed: true));
    piano.perform(const SustainPedal(pressed: false));

    expect(keys.calls, ['on 60']);
  });

  test('given a sustained note '
      'when its key is struck again '
      'then lifting the pedal leaves it to its key', () {
    piano.perform(const SustainPedal(pressed: true));
    piano.perform(const NoteOn(60, 1));
    piano.perform(const NoteOff(60));
    piano.perform(const NoteOn(60, 1));
    piano.perform(const SustainPedal(pressed: false));

    expect(keys.calls, ['on 60', 'on 60']);
  });

  test('given knobs and the pitch wheel '
      'when moved '
      'then the sound follows', () {
    piano.perform(const ControlChange(.reverb, 0.5));
    piano.perform(const PitchBend(-1));

    expect(keys.calls, ['reverb 0.25', 'bend -2.0']);
  });

  test('given notes outside the piano '
      'when played '
      'then nothing sounds', () {
    piano.perform(const NoteOn(10, 1));
    piano.perform(const NoteOff(10));

    expect(keys.calls, isEmpty);
  });

  test('given held and sustained notes, the pedal and a bend '
      'when everything is released '
      'then no note is left ringing and the pedal is up', () {
    piano.perform(const SustainPedal(pressed: true));
    piano.perform(const NoteOn(60, 1));
    piano.perform(const NoteOff(60));
    piano.perform(const NoteOn(64, 1));
    piano.perform(const PitchBend(1));
    keys.calls.clear();

    piano.releaseAll();
    expect(keys.calls, unorderedEquals(['off 60', 'off 64', 'bend 0.0']));

    keys.calls.clear();
    piano.perform(const NoteOn(67, 1));
    piano.perform(const NoteOff(67));
    piano.perform(const NoteOff(64));
    expect(keys.calls, ['on 67', 'off 67']);
  });
}
