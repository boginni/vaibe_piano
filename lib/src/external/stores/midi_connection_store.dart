import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/devices/midi_device_entity.dart';
import '../../domain/dto/entities/devices/midi_input_status_entity.dart';
import '../../domain/dto/entities/midi_event.dart';

class MidiConnectionStore {
  void Function(MidiInputStatusEntity status)? onStatus;
  void Function(MidiEvent event)? onEvent;
  void Function(Failure failure)? onFailure;

  StreamSubscription<MidiEvent>? events;
  List<MidiDeviceEntity> devices = const [];
  MidiDeviceEntity? connected;
  bool shouldConnectByItself = true;

  void dropConnection() {
    unawaited(events?.cancel());
    events = null;
    connected = null;
  }

  void tellStatus() => onStatus?.call(
    MidiInputStatusEntity(devices: devices, connected: connected),
  );
}
