import '../entities/midi_device.dart';
import '../entities/midi_event.dart';
import '../repositories/midi_input_repository.dart';

class ListenToMidiDevice {
  const ListenToMidiDevice(this._repository);

  final MidiInputRepository _repository;

  Stream<MidiEvent> call(MidiDevice device) => _repository.listen(device);
}
