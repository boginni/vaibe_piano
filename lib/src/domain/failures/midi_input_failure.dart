import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/devices/midi_device_entity.dart';

class MidiDevicesUnavailableFailure extends Failure {
  const MidiDevicesUnavailableFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'MidiDevicesUnavailableFailure: $error';
}

/// The system or the browser would not let the app read MIDI devices.
class MidiAccessDeniedFailure extends Failure {
  const MidiAccessDeniedFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'MidiAccessDeniedFailure: $error';
}

/// The browser can't read MIDI devices at all.
class MidiUnsupportedFailure extends Failure {
  const MidiUnsupportedFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'MidiUnsupportedFailure: $error';
}

class MidiDeviceFailure extends Failure {
  const MidiDeviceFailure(this.device, this.error, super.stackTrace);

  final MidiDeviceEntity device;
  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'MidiDeviceFailure: ${device.name}: $error';
}
