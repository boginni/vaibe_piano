import '../../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../../../domain/dto/entities/devices/audio_outputs_entity.dart';
import '../../../domain/failures/audio_output_failure.dart';
import '../../../domain/repositories/audio_output_repository.dart';
import 'audio_output_store.dart';

class AudioOutputController {
  const AudioOutputController(this.repository, {required this.store});

  final AudioOutputRepository repository;
  final AudioOutputStore store;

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

  // What was chosen before, as far as its devices are there. The rest stays
  // kept, for when they are plugged in again.
  Future<void> restore() async {
    final result = await repository.kept();
    if (result.isFailure) {
      store.failure = result.failure;
      result.failure.throwError();
    }
    final kept = result.success;
    AudioOutputEntity? listed(AudioOutputEntity? output) =>
        store.outputs.where((o) => o == output).firstOrNull;
    final there = AudioOutputsEntity(
      everything: listed(kept.everything),
      own: {
        for (final MapEntry(:key, :value) in kept.own.entries)
          key: ?listed(value),
      },
    );
    if (there != store.chosen) {
      await _use(there);
    }
  }

  // For one target, or for everything with null.
  Future<void> select(
    AudioOutputEntity? output, {
    AudioOutputTargetEnum? target,
  }) async {
    await _use(store.chosen.choosing(target, output));
    final kept = await repository.keep(store.chosen);
    if (kept.isFailure) {
      store.failure = kept.failure;
      kept.failure.throwError();
    }
  }

  Future<void> _use(AudioOutputsEntity outputs) async {
    store
      ..chosen = outputs
      ..failure = null;
    final result = await repository.use(outputs);
    if (result.isFailure) {
      final failure = result.failure;
      store
        ..chosen = failure is AudioOutputFailure
            ? failure.inUse
            : const AudioOutputsEntity()
        ..failure = failure;
      failure.throwError();
    }
  }
}
