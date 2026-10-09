import '../../domain/entities/midi_device.dart';
import '../../domain/entities/midi_event.dart';
import '../../domain/repositories/midi_input_repository.dart';
import '../datasources/alsa_seq_midi_datasource.dart';
import '../midi/aseqdump_line_parser.dart';

class MidiInputRepositoryImpl implements MidiInputRepository {
  const MidiInputRepositoryImpl(this._dataSource);

  final AlsaSeqMidiDataSource _dataSource;

  @override
  Future<List<MidiDevice>> listDevices() async {
    final ports = await _dataSource.listPorts();
    return [
      for (final port in ports) MidiDevice(id: port.address, name: port.name),
    ];
  }

  @override
  Stream<MidiEvent> listen(MidiDevice device) {
    return _dataSource
        .open(device.id)
        .map(AseqdumpLineParser.parse)
        .where((event) => event != null)
        .cast<MidiEvent>();
  }
}
