import 'package:flutter_soloud/flutter_soloud.dart';

class SoloudEngineDatasource {
  SoloudEngineDatasource(this._soloud);

  final SoLoud _soloud;

  PlaybackDevice? _output;

  // Null is the system default.
  PlaybackDevice? get output => _output;

  Future<void> init() async {
    // PulseAudio names the outputs as the desktop's sound settings do. ALSA
    // instead lists its plugins and the raw hardware, which bypasses the
    // sound server and takes the card away from every other app.
    try {
      await _soloud.init(bufferSize: 512, linuxAudioBackend: .pulseAudio);
    } on Exception {
      await _soloud.init(bufferSize: 512);
    }
    // Sustain pedal passages stack up far more than the default 16 voices.
    _soloud.setMaxActiveVoiceCount(96);
    _soloud.setGlobalVolume(0.6);
  }

  // Asking the sound system can stall playback briefly: call on demand only.
  List<PlaybackDevice> listOutputs() => _soloud.listPlaybackDevices();

  // Sounds that are playing carry over.
  Future<void> changeOutput(PlaybackDevice? device) async {
    await _soloud.changeDevice(newDevice: device);
    _output = device;
  }

  void dispose() {
    if (_soloud.isInitialized) {
      _soloud.deinit();
    }
  }
}
