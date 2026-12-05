import 'package:flutter/services.dart';

import '../../domain/dto/entities/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../dto/models/midi_event_model.dart';
import 'midi_datasource.dart';

// macOS's CoreMIDI, read in the runner (macos/Runner/CoreMidiInput.swift):
// its callback can't reach Dart through FFI. A device is a source's CoreMIDI
// unique id, which stays the same while it comes and goes.
class CoreMidiDatasource implements MidiDatasource {
  const CoreMidiDatasource();

  static const _methods = MethodChannel('vaibe_piano/midi');
  static const _events = EventChannel('vaibe_piano/midi/events');

  @override
  Future<List<MidiDeviceEntity>> listDevices() async {
    final devices = await _methods.invokeListMethod<Map<Object?, Object?>>(
      'listDevices',
    );
    return [
      for (final device in devices ?? const <Map<Object?, Object?>>[])
        MidiDeviceEntity(
          id: device['id']! as String,
          name: device['name']! as String,
        ),
    ];
  }

  @override
  Stream<MidiEvent> events(String deviceId) => _events
      .receiveBroadcastStream(deviceId)
      .map((message) => MidiEventModel.fromShortMessage(message as int))
      .where((event) => event != null)
      .cast<MidiEvent>();
}
