import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import '../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../domain/failures/audio_output_failure.dart';
import '../../domain/repositories/audio_output_repository.dart';
import '../datasources/audio_output_choice_datasource.dart';
import '../datasources/soloud_engine_datasource.dart';

class AudioOutputRepositoryImpl implements AudioOutputRepository {
  const AudioOutputRepositoryImpl(this.engine, this.choice);

  final SoloudEngineDatasource engine;
  final AudioOutputChoiceDatasource choice;

  @override
  Future<Result<String?>> savedOutput() async {
    try {
      return Result.success(await choice.read());
    } catch (e, s) {
      return Result.failure(AudioOutputsUnavailableFailure(e, s));
    }
  }

  @override
  Future<Result<List<AudioOutputEntity>>> listOutputs() async {
    try {
      return Result.success([
        for (final device in engine.listOutputs())
          AudioOutputEntity(id: device.id, name: device.name),
      ]);
    } catch (e, s) {
      return Result.failure(AudioOutputsUnavailableFailure(e, s));
    }
  }

  @override
  Future<Result<void>> selectOutput(AudioOutputEntity? output) async {
    final previous = engine.output;
    try {
      await engine.changeOutput(output == null ? null : _find(output.name));
      await choice.write(output?.name);
      return const Result.success();
    } catch (e, s) {
      return Result.failure(
        AudioOutputFailure(
          output: output,
          inUse: await _fallBackTo(previous),
          error: e,
          stackTrace: s,
        ),
      );
    }
  }

  PlaybackDevice _find(String name) {
    for (final device in engine.listOutputs()) {
      if (device.name == name) {
        return device;
      }
    }
    throw StateError('$name is no longer available');
  }

  Future<AudioOutputEntity?> _fallBackTo(PlaybackDevice? previous) async {
    if (previous != null) {
      try {
        await engine.changeOutput(previous);
        return AudioOutputEntity(id: previous.id, name: previous.name);
      } catch (_) {}
    }
    await engine.changeOutput(null);
    return null;
  }
}
