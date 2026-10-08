import '../entities/midi_device.dart';
import '../entities/midi_event.dart';

abstract interface class MidiInputRepository {
  Future<List<MidiDevice>> listDevices();

  /// Events played on [device]. The stream closes when the device goes away
  /// and stops listening when the subscription is cancelled.
  Stream<MidiEvent> listen(MidiDevice device);
}
