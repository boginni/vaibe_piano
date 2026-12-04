import 'midi_device_entity.dart';

class MidiInputStatusEntity {
  const MidiInputStatusEntity({
    this.devices = const [],
    this.connected,
  });

  final List<MidiDeviceEntity> devices;
  final MidiDeviceEntity? connected;
}
