import '../entities/audio_output.dart';
import '../repositories/audio_output_repository.dart';

class SelectAudioOutput {
  const SelectAudioOutput(this._repository);

  final AudioOutputRepository _repository;

  /// Plays through [output], or the system default when null.
  Future<void> call(AudioOutput? output) => _repository.selectOutput(output);
}
