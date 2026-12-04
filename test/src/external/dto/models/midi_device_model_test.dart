import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/dto/models/midi_device_model.dart';

void main() {
  test('given an aconnect listing '
      'when parsed '
      'then only hardware ports are listed', () {
    final devices = MidiDeviceModel.listFromAconnect('''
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

    expect(
      [for (final device in devices) (device.id, device.name)],
      [('40:0', 'CASIO USB-MIDI'), ('40:1', 'CASIO USB-MIDI (port 2)')],
    );
  });
}
