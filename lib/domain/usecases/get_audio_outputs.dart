import '../entities/audio_output.dart';
import '../repositories/audio_output_repository.dart';

class GetAudioOutputs {
  const GetAudioOutputs(this._repository);

  final AudioOutputRepository _repository;

  List<AudioOutput> call() => _repository.listOutputs();
}
