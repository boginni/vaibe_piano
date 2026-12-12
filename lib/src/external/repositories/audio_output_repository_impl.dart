import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import '../../domain/dto/entities/devices/audio_output_entity.dart';
import '../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../../domain/dto/entities/devices/audio_outputs_entity.dart';
import '../../domain/failures/audio_output_failure.dart';
import '../../domain/repositories/audio_output_repository.dart';
import '../datasources/audio_output_choice_datasource.dart';
import '../datasources/soloud_engine_datasource.dart';
import '../datasources/soloud_routes_datasource.dart';

// The engine plays on the player's own output, the quickest way out: what
// else has another device is sent there from the engine.
class AudioOutputRepositoryImpl implements AudioOutputRepository {
  const AudioOutputRepositoryImpl(this.engine, this.routes, this.choice);

  final SoloudEngineDatasource engine;
  final SoloudRoutesDatasource routes;
  final AudioOutputChoiceDatasource choice;

  static const _sent = [
    AudioOutputTargetEnum.playback,
    AudioOutputTargetEnum.metronome,
  ];

  @override
  Future<Result<AudioOutputsEntity>> kept() async {
    try {
      final everything = await choice.read();
      return Result.success(
        AudioOutputsEntity(
          everything: _named(everything),
          own: {
            for (final target in AudioOutputTargetEnum.values)
              target: ?_named(await choice.read(target.name)),
          },
        ),
      );
    } catch (e, s) {
      return Result.failure(AudioOutputsUnavailableFailure(e, s));
    }
  }

  static AudioOutputEntity? _named(String? name) =>
      name == null ? null : AudioOutputEntity(id: -1, name: name);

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

  @override
  Future<Result<void>> use(AudioOutputsEntity outputs) async {
    final main = outputs.of(AudioOutputTargetEnum.mySound);
    final previous = engine.output;
    try {
      if (main?.name != previous?.name) {
        await engine.changeOutput(main == null ? null : _find(main.name));
      }
    } catch (e, s) {
      final inUse = await _fallBackTo(previous);
      await _sendAll(null, inUse);
      return Result.failure(
        AudioOutputFailure(
          output: main,
          inUse: AudioOutputsEntity(everything: inUse),
          error: e,
          stackTrace: s,
        ),
      );
    }
    return _sendAll(outputs, main);
  }

  Future<Result<void>> _sendAll(
    AudioOutputsEntity? outputs,
    AudioOutputEntity? main,
  ) async {
    Result<void> result = const Result.success();
    var used = outputs ?? AudioOutputsEntity(everything: main);
    for (final target in _sent) {
      final output = used.of(target);
      try {
        await routes.send(target, _apart(output, main));
      } catch (e, s) {
        // It is heard with the rest, on the engine's device.
        used = main == null
            ? used.choosing(target, null)
            : used.choosing(target, main);
        result = Result.failure(
          AudioOutputFailure(
            output: output,
            inUse: used,
            error: e,
            stackTrace: s,
          ),
        );
      }
    }
    return result;
  }

  // The device to send it to, null when it is the one the engine plays on.
  String? _apart(AudioOutputEntity? output, AudioOutputEntity? main) {
    if (output == main) {
      return null;
    }
    if (output != null) {
      return output.name;
    }
    for (final device in engine.listOutputs()) {
      if (device.isDefault) {
        return device.name == main?.name ? null : device.name;
      }
    }
    return null;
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
