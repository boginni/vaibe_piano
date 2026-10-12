import 'dart:typed_data';

import 'package:flutter_soloud/flutter_soloud.dart';

/// Thin wrapper over SoLoud: one loaded sample per key, one voice per
/// sounding key, plus named one-shot samples that ring out on their own.
class SoLoudAudioDataSource {
  static const _releaseTime = Duration(milliseconds: 220);
  static const _retriggerTime = Duration(milliseconds: 40);

  final SoLoud _soloud = SoLoud.instance;
  final Map<int, AudioSource> _sources = {};
  final Map<int, SoundHandle> _voices = {};
  final Map<String, AudioSource> _oneShots = {};

  Future<void> init() async {
    await _soloud.init(bufferSize: 512);
    // Sustain pedal passages stack up far more than the default 16 voices.
    _soloud.setMaxActiveVoiceCount(96);
    _soloud.setGlobalVolume(0.6);
  }

  Future<void> loadSample(int key, Uint8List wav) async {
    _sources[key] = await _soloud.loadMem('piano_$key.wav', wav);
  }

  void play(int key, double volume) {
    final source = _sources[key];
    if (source == null) return;
    _fadeOut(key, _retriggerTime);
    _voices[key] = _soloud.play(source, volume: volume);
  }

  void release(int key) => _fadeOut(key, _releaseTime);

  Future<void> loadOneShot(String name, Uint8List wav) async {
    _oneShots[name] = await _soloud.loadMem('$name.wav', wav);
  }

  void playOneShot(String name, double volume) {
    final source = _oneShots[name];
    if (source == null) return;
    _soloud.play(source, volume: volume);
  }

  Future<void> dispose() async {
    _voices.clear();
    _sources.clear();
    _oneShots.clear();
    if (_soloud.isInitialized) _soloud.deinit();
  }

  void _fadeOut(int key, Duration time) {
    final handle = _voices.remove(key);
    if (handle == null || !_soloud.getIsValidVoiceHandle(handle)) return;
    _soloud.fadeVolume(handle, 0, time);
    _soloud.scheduleStop(handle, time);
  }
}
