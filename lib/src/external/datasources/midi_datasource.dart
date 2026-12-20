import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import 'this_platform_midi_datasource.dart'
    if (dart.library.io) 'this_platform_midi_datasource_io.dart'
    if (dart.library.js_interop) 'this_platform_midi_datasource_web.dart'
    as this_platform;

abstract interface class MidiDatasource {
  /// QUIRK: a conditional import, as WinMM's FFI can't build for the web.
  static MidiDatasource forThisPlatform() => this_platform.midiDatasource();

  Future<List<MidiDeviceEntity>> listDevices();

  Stream<MidiEvent> events(String deviceId);

  /// Returns a tick per device change, null where [MidiDatasource] must poll.
  Stream<void>? deviceChanges();
}
