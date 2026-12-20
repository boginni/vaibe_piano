import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import 'midi_datasource.dart';

class NoMidiDatasource implements MidiDatasource {
  const NoMidiDatasource();

  @override
  Future<List<MidiDeviceEntity>> listDevices() async => const [];

  @override
  Stream<MidiEvent> events(String deviceId) => const Stream.empty();

  @override
  Stream<void>? deviceChanges() => null;
}
