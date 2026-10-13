import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/data/datasources/alsa_seq_midi_datasource.dart';
import 'package:vaibe_piano/data/midi/aseqdump_line_parser.dart';
import 'package:vaibe_piano/domain/entities/midi_event.dart';
import 'package:vaibe_piano/domain/entities/piano_control.dart';

void main() {
  test('decodes note on and note off', () {
    final on = AseqdumpLineParser.parse(
      ' 40:0   Note on                 0, note 36, velocity 127',
    ) as NoteOn;
    expect(on.note, 36);
    expect(on.velocity, 1.0);

    final off = AseqdumpLineParser.parse(
      ' 40:0   Note off                0, note 36, velocity 101',
    ) as NoteOff;
    expect(off.note, 36);
  });

  test('treats note on with zero velocity as note off', () {
    final event = AseqdumpLineParser.parse(
      ' 40:0   Note on                 0, note 64, velocity 0',
    );

    expect(event, isA<NoteOff>());
  });

  test('decodes the sustain pedal and ignores other controllers', () {
    SustainPedal pedal(int value) => AseqdumpLineParser.parse(
      ' 40:0   Control change          0, controller 64, value $value',
    ) as SustainPedal;

    expect(pedal(127).pressed, isTrue);
    expect(pedal(0).pressed, isFalse);
    expect(
      AseqdumpLineParser.parse(
        ' 40:0   Control change          0, controller 88, value 123',
      ),
      isNull,
    );
  });

  test('decodes the sound knobs', () {
    ControlChange knob(int controller, int value) => AseqdumpLineParser.parse(
      ' 40:0   Control change          0, controller $controller, '
      'value $value',
    ) as ControlChange;

    const controllers = {
      74: PianoControl.cutoff,
      71: PianoControl.resonance,
      73: PianoControl.attack,
      93: PianoControl.chorus,
      94: PianoControl.delay,
      91: PianoControl.reverb,
      1: PianoControl.modulation,
    };
    controllers.forEach((controller, control) {
      expect(knob(controller, 0).control, control);
    });
    expect(knob(74, 0).value, 0.0);
    expect(knob(74, 127).value, 1.0);
  });

  test('decodes pitch bend across its whole range', () {
    PitchBend bend(int value) => AseqdumpLineParser.parse(
      ' 40:0   Pitch bend              0, value $value',
    ) as PitchBend;

    expect(bend(0).amount, 0.0);
    expect(bend(8191).amount, 1.0);
    expect(bend(-8192).amount, -1.0);
  });

  test('ignores headers and other messages', () {
    for (final line in [
      'Waiting for data. Press Ctrl+C to end.',
      'Source  Event                  Ch  Data',
      '  0:1   Port subscribed            129:2 -> 130:0',
      ' 40:0   Program change          0, program 5',
    ]) {
      expect(AseqdumpLineParser.parse(line), isNull);
    }
  });

  test('lists only hardware ports', () {
    final ports = AlsaSeqMidiDataSource.parsePorts('''
client 0: 'System' [type=kernel]
    0 'Timer           '
    1 'Announce        '
client 14: 'Midi Through' [type=kernel]
    0 'Midi Through Port-0'
client 40: 'CASIO USB-MIDI' [type=kernel,card=6]
    0 'CASIO USB-MIDI MIDI 1'
    1 'CASIO USB-MIDI MIDI 2'
client 129: 'Chrome (output)' [type=user,pid=1234]
    0 'port-0'
''');

    expect(ports, [
      (address: '40:0', name: 'CASIO USB-MIDI'),
      (address: '40:1', name: 'CASIO USB-MIDI (port 2)'),
    ]);
  });
}
