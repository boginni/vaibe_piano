import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../../domain/dto/entities/devices/audio_outputs_entity.dart';
import '../../domain/failures/audio_output_failure.dart';
import '../../domain/repositories/audio_output_repository.dart';
import '../datasources/audio_output_choice_datasource.dart';
import '../datasources/soloud_engine_datasource.dart';
import '../datasources/soloud_routes_datasource.dart';
import '../dto/models/audio_output_model.dart';

/// The engine plays on the player's own output, the quickest way out: what
/// else has another device is sent there from the engine.
class AudioOutputRepositoryImpl implements AudioOutputRepository {
  const AudioOutputRepositoryImpl(this.engine, this.routes, this.choice);

  final SoloudEngineDatasource engine;
  final SoloudRoutesDatasource routes;
  final AudioOutputChoiceDatasource choice;

  @override
  Future<Result<AudioOutputsEntity>> kept() async {
    try {
      final everything = await choice.read();

      return Result.success(
        AudioOutputsEntity(
          everything: everything == null
              ? null
              : AudioOutputModel.fromSavedName(everything),
          own: {
            for (final target in AudioOutputTargetEnum.values)
              if (await choice.read(target.name) case final savedName?)
                target: AudioOutputModel.fromSavedName(savedName),
          },
        ),
      );
    } catch (e, s) {
      return Result.failure(AudioOutputsUnavailableFailure(e, s));
    }
  }

  @override
  Future<Result<void>> keep(AudioOutputsEntity outputs) async {
    try {
      await choice.write(outputs.everything?.name);

      for (final target in AudioOutputTargetEnum.values) {
        await choice.write(outputs.own[target]?.name, target.name);
      }

      return const Result.success();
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

  /// What can't be sent to its own device is heard with the rest, on the
  /// engine's.
  @override
  Future<Result<void>> use(AudioOutputsEntity outputs) async {
    var usedOutputs = outputs;

    var engineOutput = outputs.of(AudioOutputTargetEnum.mySound);

    Failure? engineFailure;

    final previousOutput = engine.output;

    try {
      if (engineOutput?.name != previousOutput?.name) {
        await engine.changeOutput(
          engineOutput == null ? null : engine.findOutput(engineOutput.name),
        );
      }
    } catch (e, s) {
      AudioOutputEntity? fallback;

      if (previousOutput != null) {
        try {
          await engine.changeOutput(previousOutput);

          fallback = AudioOutputEntity(
            id: previousOutput.id,
            name: previousOutput.name,
          );
        } catch (_) {}
      }

      if (fallback == null) {
        await engine.changeOutput(null);
      }

      usedOutputs = AudioOutputsEntity(everything: fallback);
      engineFailure = AudioOutputFailure(
        output: engineOutput,
        inUse: usedOutputs,
        error: e,
        stackTrace: s,
      );

      engineOutput = fallback;
    }

    Failure? routeFailure;

    for (final target in AudioOutputTargetEnum.values) {
      if (target == AudioOutputTargetEnum.mySound) {
        continue;
      }

      final output = usedOutputs.of(target);

      try {
        final device = output == engineOutput
            ? null
            : output?.name ?? engine.findSystemDefaultOutput()?.name;
        final isEngineDevice = device == engineOutput?.name;

        await routes.send(target, isEngineDevice ? null : device);
      } catch (e, s) {
        usedOutputs = usedOutputs.choosing(target, engineOutput);
        routeFailure = AudioOutputFailure(
          output: output,
          inUse: usedOutputs,
          error: e,
          stackTrace: s,
        );
      }
    }

    final failure = engineFailure ?? routeFailure;

    return failure == null ? const Result.success() : Result.failure(failure);
  }
}
