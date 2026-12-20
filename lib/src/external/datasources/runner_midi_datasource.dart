import 'package:flutter/services.dart';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/midi_event.dart';
import '../dto/models/midi_event_model.dart';
import 'midi_datasource.dart';

/// QUIRK: CoreMIDI's callback can't go through FFI, so the runner reads it.
class RunnerMidiDatasource implements MidiDatasource {
  const RunnerMidiDatasource({
    this.methodChannel = const MethodChannel('vaibe_piano/midi'),
    this.eventChannel = const EventChannel('vaibe_piano/midi/events'),
  });

  final MethodChannel methodChannel;
  final EventChannel eventChannel;

  @override
  Stream<void>? deviceChanges() => null;

  @override
  Future<List<MidiDeviceEntity>> listDevices() async {
    final devices = await methodChannel.invokeListMethod<Map<Object?, Object?>>(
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
  Stream<MidiEvent> events(String deviceId) => eventChannel
      .receiveBroadcastStream(deviceId)
      .map((message) => MidiEventModel.fromShortMessage(message as int).event)
      .where((event) => event != null)
      .cast<MidiEvent>();
}
