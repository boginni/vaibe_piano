import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/external/dto/models/midi_event_model.dart';

void main() {
  MidiEvent? read(int status, int data1, [int data2 = 0]) =>
      MidiEventModel.fromShortMessage(status | data1 << 8 | data2 << 16).event;

  T event<T>(int status, int data1, [int data2 = 0]) =>
      read(status, data1, data2)! as T;

  test('given note on and note off messages on any channel '
      'when read '
      'then they become note events, a silent note on a note off', () {
    expect(event<NoteOnEvent>(0x90, 36, 127).velocity, 1.0);
    expect(event<NoteOnEvent>(0x93, 60, 64).note, 60);
    expect(event<NoteOffEvent>(0x80, 36, 101).note, 36);
    expect(read(0x90, 64), isA<NoteOffEvent>());
  });

  test('given controller messages '
      'when read '
      'then 64 is the sustain pedal and unknown ones keep their number and '
      'channel', () {
    expect(event<SustainPedalEvent>(0xB0, 64, 127).pressed, isTrue);
    expect(event<SustainPedalEvent>(0xB0, 64, 10).pressed, isFalse);

    final button = event<ControllerChangeEvent>(0xB2, 88, 123);

    expect((button.number, button.value, button.channel), (88, 123, 2));
  });

  test('given the sound knobs '
      'when read '
      'then each maps to its control', () {
    const controllers = {
      74: SoundControlEnum.cutoff,
      71: SoundControlEnum.resonance,
      72: SoundControlEnum.release,
      73: SoundControlEnum.attack,
      93: SoundControlEnum.chorus,
      94: SoundControlEnum.delay,
      91: SoundControlEnum.reverb,
      1: SoundControlEnum.modulation,
    };

    controllers.forEach((controller, control) {
      expect(event<ControlChangeEvent>(0xB0, controller).control, control);
    });
    expect(event<ControlChangeEvent>(0xB0, 74, 127).value, 1.0);
    expect(event<ControlChangeEvent>(0xB0, 91, 127).value, 2.0);
  });

  test('given the pitch wheel at its ends '
      'when read '
      'then it spans -1 to 1', () {
    expect(event<PitchBendEvent>(0xE0, 0, 0).amount, -1.0);
    expect(event<PitchBendEvent>(0xE0, 0, 64).amount, 0.0);
    expect(event<PitchBendEvent>(0xE0, 127, 127).amount, 1.0);
  });

  test('given a sound button pressed on the keyboard '
      'when read '
      'then it is its program, on its channel', () {
    final program = event<ProgramChangeEvent>(0xC1, 5);

    expect((program.program, program.channel), (5, 1));
  });

  test('given a clock and other system messages '
      'when read '
      'then they are ignored', () {
    expect(read(0xF8, 0), isNull);
    expect(read(0xA0, 60, 10), isNull);
  });
}
