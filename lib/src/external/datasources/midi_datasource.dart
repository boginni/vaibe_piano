import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import 'this_platform_midi_datasource.dart'
    if (dart.library.io) 'this_platform_midi_datasource_io.dart'
    if (dart.library.js_interop) 'this_platform_midi_datasource_web.dart'
    as this_platform;

abstract interface class MidiDatasource {
  /// Picked by a conditional import: WinMM's FFI can't be built for the web,
  /// nor Web MIDI for the desktop.
  static MidiDatasource forThisPlatform() => this_platform.midiDatasource();

  Future<List<MidiDeviceEntity>> listDevices();

  Stream<MidiEvent> events(String deviceId);

  /// A tick each time a device may have come or gone, or null where devices
  /// can only be polled.
  Stream<void>? deviceChanges();
}
