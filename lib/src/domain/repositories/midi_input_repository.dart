import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/devices/midi_device_entity.dart';
import '../dto/entities/midi_event.dart';
import '../dto/entities/devices/midi_input_status_entity.dart';

abstract interface class MidiInputRepository {
  Stream<Result<MidiInputStatusEntity>> watchStatus();

  Stream<MidiEvent> watchEvents();

  Future<Result<void>> connect(MidiDeviceEntity device);

  Future<Result<void>> disconnect();
}
