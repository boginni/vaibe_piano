import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/domain/entities/midi_event.dart';
import 'package:vaibe_piano/domain/entities/piano_control.dart';
import 'package:vaibe_piano/domain/repositories/sound_repository.dart';
import 'package:vaibe_piano/domain/usecases/perform_midi_event.dart';

class _FakeSound implements SoundRepository {
  final List<String> calls = [];

  @override
  Future<void> initialize() async {}

  @override
  void noteOn(int note, double velocity) => calls.add('on $note');

  @override
  void noteOff(int note) => calls.add('off $note');

  @override
  void setControl(PianoControl control, double value) =>
      calls.add('${control.name} $value');

  @override
  void setPitchBend(double amount) => calls.add('bend $amount');

  @override
  Future<void> dispose() async {}
}

void main() {
  late _FakeSound sound;
  late PerformMidiEvent perform;

  setUp(() {
    sound = _FakeSound();
    perform = PerformMidiEvent(sound);
  });

  test('plays and releases a note', () {
    perform(const NoteOn(60, 1));
    perform(const NoteOff(60));

    expect(sound.calls, ['on 60', 'off 60']);
  });

  test('holds released notes until the pedal lifts', () {
    perform(const SustainPedal(pressed: true));
    perform(const NoteOn(60, 1));
    perform(const NoteOff(60));
    expect(sound.calls, ['on 60']);

    perform(const SustainPedal(pressed: false));
    expect(sound.calls, ['on 60', 'off 60']);
  });

  test('keeps a key that is still held when the pedal lifts', () {
    perform(const NoteOn(60, 1));
    perform(const SustainPedal(pressed: true));
    perform(const SustainPedal(pressed: false));

    expect(sound.calls, ['on 60']);
  });

  test('passes knobs and the pitch wheel on to the sound', () {
    perform(const ControlChange(.reverb, 0.5));
    perform(const PitchBend(-1));

    expect(sound.calls, ['reverb 0.5', 'bend -1.0']);
  });

  test('ignores notes outside the piano range', () {
    perform(const NoteOn(10, 1));
    perform(const NoteOff(10));

    expect(sound.calls, isEmpty);
  });
}
