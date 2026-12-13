import 'dart:async';

import '../../domain/dto/entities/devices/midi_device_entity.dart';

class MidiDeviceScanStore {
  void Function(List<MidiDeviceEntity> devices)? onDevices;
  void Function(Object error, StackTrace stackTrace)? onError;
  StreamSubscription<void>? changes;
  Timer? waitToSettle;
  Timer? polling;
  bool didLastScanFail = false;
}
