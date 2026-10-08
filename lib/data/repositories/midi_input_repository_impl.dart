import '../../domain/entities/midi_device.dart';
import '../../domain/entities/midi_event.dart';
import '../../domain/repositories/midi_input_repository.dart';
import '../datasources/alsa_raw_midi_datasource.dart';
import '../midi/midi_message_parser.dart';

class MidiInputRepositoryImpl implements MidiInputRepository {
  const MidiInputRepositoryImpl(this._dataSource);

  final AlsaRawMidiDataSource _dataSource;

  @override
  Future<List<MidiDevice>> listDevices() async {
    final ports = await _dataSource.listPorts();
    return [
      for (final port in ports) MidiDevice(id: port.path, name: port.name),
    ];
  }

  @override
  Stream<MidiEvent> listen(MidiDevice device) {
    final parser = MidiMessageParser();
    return _dataSource.open(device.id).expand(parser.parse);
  }
}
