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
    try {
      await _soloud.init(bufferSize: 512, linuxAudioBackend: .pulseAudio);
    } on Exception {
      await _soloud.init(bufferSize: 512);
    }

    _soloud.setMaxActiveVoiceCount(96);
    _soloud.setGlobalVolume(globalVolume);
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
