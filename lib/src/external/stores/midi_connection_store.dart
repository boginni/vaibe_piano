import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/devices/midi_input_status_entity.dart';
import '../../domain/dto/entities/midi_event.dart';

class MidiConnectionStore {
  final statuses = StreamController<Result<MidiInputStatusEntity>>.broadcast();

  /// QUIRK: synchronous, so a key reaches the sound in the same call.
  final events = StreamController<MidiEvent>.broadcast(sync: true);

  StreamSubscription<MidiEvent>? connection;
  List<MidiDeviceEntity> devices = const [];
  MidiDeviceEntity? connected;
  bool shouldConnectByItself = true;

  MidiInputStatusEntity get status =>
      MidiInputStatusEntity(devices: devices, connected: connected);
}
