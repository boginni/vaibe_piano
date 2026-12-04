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
    final selected = store.state.selected;

    if (result.isFailure) {
      store.state = AudioOutputStoreState.failure(
        result.failure,
        store.state.outputs,
        selected,
      );
      result.failure.throwError();
    }

    store.state = AudioOutputStoreState.ready(result.success, selected);
  }

  Future<void> select(AudioOutputEntity? output) async {
    final outputs = store.state.outputs;
    store.state = AudioOutputStoreState.ready(outputs, output);
    final result = await repository.selectOutput(output);

    if (result.isFailure) {
      final failure = result.failure;
      store.state = AudioOutputStoreState.failure(
        failure,
        outputs,
        failure is AudioOutputFailure ? failure.inUse : null,
      );
      failure.throwError();
    }
  }
}
