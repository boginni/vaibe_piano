import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import '../stores/soloud_engine_store.dart';

class SoloudEngineDatasource {
  const SoloudEngineDatasource(
    this._soloud, {
    required this.store,
    this.globalVolume = 0.6,
  });

  final SoLoud _soloud;
  final SoloudEngineStore store;
  final double globalVolume;

  PlaybackDevice? get output => store.output;

  Future<void> init() async {
    final pulseResult = await _tryPulseAudio();

    if (pulseResult.isFailure) {
      await _soloud.init(bufferSize: 512);
    }

    _soloud.setMaxActiveVoiceCount(96);
    _soloud.setGlobalVolume(globalVolume);
  }

  Future<Result<void>> _tryPulseAudio() async {
    try {
      await _soloud.init(bufferSize: 512, linuxAudioBackend: .pulseAudio);

      return const Result.success();
    } on Exception catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  /// Back to the output used before, or to the system's when that one is gone
  /// too. Returns the one it plays on.
  Future<PlaybackDevice?> goBackTo(PlaybackDevice? previousOutput) async {
    if (previousOutput != null) {
      final backResult = await _tryOutput(previousOutput);

      if (backResult.isSuccess) {
        return previousOutput;
      }
    }

    await changeOutput(null);

    return null;
  }

  Future<Result<void>> _tryOutput(PlaybackDevice device) async {
    try {
      await changeOutput(device);

      return const Result.success();
    } catch (e, s) {
      return Result.failureFromCatch(e, s);
    }
  }

  List<PlaybackDevice> listOutputs() => _soloud.listPlaybackDevices();

  PlaybackDevice findOutput(String name) => listOutputs().firstWhere(
    (device) => device.name == name,
    orElse: () => throw StateError('$name is no longer available'),
  );

  PlaybackDevice? findSystemDefaultOutput() =>
      listOutputs().where((device) => device.isDefault).firstOrNull;

  Future<void> changeOutput(PlaybackDevice? device) async {
    await _soloud.changeDevice(newDevice: device);
    store.output = device;
  }

  void dispose() {
    if (_soloud.isInitialized) {
      _soloud.deinit();
    }
  }
}
