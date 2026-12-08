import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/devices/midi_device_entity.dart';
import '../dto/entities/midi_event.dart';
import '../dto/entities/devices/midi_input_status_entity.dart';

abstract interface class MidiInputRepository {
  void watch({
    required void Function(MidiInputStatusEntity status) onStatus,
    required void Function(MidiEvent event) onEvent,
    required void Function(Failure failure) onFailure,
  });

  void connect(MidiDeviceEntity device);

  void disconnect();

  void stopWatching();
}
