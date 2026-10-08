import '../entities/midi_device.dart';
import '../repositories/midi_input_repository.dart';

class GetMidiDevices {
  const GetMidiDevices(this._repository);

  final MidiInputRepository _repository;

  Future<List<MidiDevice>> call() => _repository.listDevices();
}
