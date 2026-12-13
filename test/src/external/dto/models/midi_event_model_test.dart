import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/midi_event.dart';
import 'package:vaibe_piano/src/domain/dto/entities/sound/sound_control_enum.dart';
import 'package:vaibe_piano/src/external/dto/models/midi_event_model.dart';

void main() {
  MidiEvent? parse(String line) => MidiEventModel.fromAseqdumpLine(line).event;

  test('given note on and note off lines '
      'when parsed '
      'then they become note events', () {
    final on =
        parse(
              ' 40:0   Note on                 0, note 36, velocity 127',
            )!
            as NoteOnEvent;
    expect(on.note, 36);
    expect(on.velocity, 1.0);

    final off =
        parse(
              ' 40:0   Note off                0, note 36, velocity 101',
            )!
            as NoteOffEvent;
    expect(off.note, 36);
  });

  test('given a note on with zero velocity '
      'when parsed '
      'then it is a note off', () {
    final event = parse(
      ' 40:0   Note on                 0, note 64, velocity 0',
    );

    expect(event, isA<NoteOffEvent>());
  });

  test('given controller lines '
      'when parsed '
      'then 64 is the sustain pedal and unknown ones keep their number', () {
    SustainPedalEvent pedal(int value) =>
        parse(' 40:0   Control change          0, controller 64, value $value')!
            as SustainPedalEvent;

    expect(pedal(127).pressed, isTrue);
    expect(pedal(0).pressed, isFalse);
    final button =
        parse(' 40:0   Control change          0, controller 88, value 123')!
            as ControllerChangeEvent;
    expect((button.number, button.value), (88, 123));
  });

  test('given the sound knobs '
      'when parsed '
      'then each maps to its control', () {
    ControlChangeEvent knob(int controller, int value) =>
        parse(
              ' 40:0   Control change          0, controller $controller, '
              'value $value',
            )!
            as ControlChangeEvent;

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
      expect(knob(controller, 0).control, control);
    });
    expect(knob(74, 0).value, 0.0);
    expect(knob(74, 127).value, 1.0);
    expect(knob(91, 127).value, 2.0);
  });

  test('given the pitch wheel at its ends '
      'when parsed '
      'then it spans -1 to 1', () {
    PitchBendEvent bend(int value) =>
        parse(' 40:0   Pitch bend              0, value $value')!
            as PitchBendEvent;

    expect(bend(0).amount, 0.0);
    expect(bend(8191).amount, 1.0);
    expect(bend(-8192).amount, -1.0);
  });

  test('given a sound button pressed on the keyboard '
      'when parsed '
      'then it is its program', () {
    final event = parse(' 40:0   Program change          0, program 5');
    expect((event! as ProgramChangeEvent).program, 5);
  });

  test('given headers and other messages '
      'when parsed '
      'then they are ignored', () {
    for (final line in [
      'Waiting for data. Press Ctrl+C to end.',
      'Source  Event                  Ch  Data',
      '  0:1   Port subscribed            129:2 -> 130:0',
    ]) {
      expect(parse(line), isNull);
    }
  });

  test(
    'given WinMM short messages on any channel '
    'when they are read '
    'then they map as aseqdump lines do',
    () {
      MidiEvent? read(int status, int data1, [int data2 = 0]) =>
          MidiEventModel.fromShortMessage(status | data1 << 8 | data2 << 16)
              .event;
      T event<T>(int status, int data1, [int data2 = 0]) =>
          read(status, data1, data2)! as T;

      expect(event<NoteOnEvent>(0x90, 60, 127).velocity, 1.0);
      expect(event<NoteOnEvent>(0x93, 60, 64).note, 60);
      expect(read(0x90, 60), isA<NoteOffEvent>());
      expect(event<NoteOffEvent>(0x80, 62, 40).note, 62);
      expect(event<SustainPedalEvent>(0xB0, 64, 127).pressed, isTrue);
      expect(event<SustainPedalEvent>(0xB0, 64, 10).pressed, isFalse);
      expect(event<ControlChangeEvent>(0xB0, 91, 127).value, 2.0);
      expect(event<PitchBendEvent>(0xE0, 0, 0).amount, -1.0);
      expect(event<PitchBendEvent>(0xE0, 0, 64).amount, 0.0);
      expect(event<PitchBendEvent>(0xE0, 127, 127).amount, 1.0);
      expect(event<ProgramChangeEvent>(0xC0, 5).program, 5);
      expect(event<ControllerChangeEvent>(0xB0, 67, 127).number, 67);
      expect(read(0xF8, 0), isNull);
    },
  );
}
