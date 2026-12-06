import '../../../domain/dto/entities/audio_output_entity.dart';
import '../../../domain/failures/audio_output_failure.dart';
import '../../../domain/repositories/audio_output_repository.dart';
import 'audio_output_store.dart';

class AudioOutputController {
  const AudioOutputController(this.repository, {required this.store});

  final AudioOutputRepository repository;
  final AudioOutputStore store;

  // Listing can stall playback: only on demand, never on a timer.
  Future<void> refresh() async {
    final result = await repository.listOutputs();
    store.listed = true;

    if (result.isFailure) {
      store.failure = result.failure;
      result.failure.throwError();
    }

    store.outputs = result.success;
    store.failure = null;
  }

  Future<void> select(AudioOutputEntity? output) async {
    store.selected = output;
    store.failure = null;
    final result = await repository.selectOutput(output);

    if (result.isFailure) {
      final failure = result.failure;
      store.selected = failure is AudioOutputFailure ? failure.inUse : null;
      store.failure = failure;
      failure.throwError();
    }
  }
}
