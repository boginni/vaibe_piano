import 'package:flutter/services.dart';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../dto/models/midi_event_model.dart';
import 'midi_datasource.dart';

class CoreMidiDatasource implements MidiDatasource {
  const CoreMidiDatasource();

  static const _methods = MethodChannel('vaibe_piano/midi');
  static const _events = EventChannel('vaibe_piano/midi/events');

  @override
  Stream<void>? deviceChanges() => null;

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
