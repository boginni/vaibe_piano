import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_soloud/flutter_soloud.dart';

/// Thin wrapper over SoLoud: one loaded sample per key, one voice per
/// sounding key, plus named one-shot samples that ring out on their own.
/// The keys play through their own mixing bus so that their volume and
/// effects leave the one-shots untouched.
class SoLoudAudioDataSource {
  static const _releaseTime = Duration(milliseconds: 220);
  static const _retriggerTime = Duration(milliseconds: 40);
  static const _vibratoTick = Duration(milliseconds: 10);
  static const double _vibratoRate = 5.5;

  final SoLoud _soloud = SoLoud.instance;
  final Map<int, AudioSource> _sources = {};
  final Map<int, SoundHandle> _voices = {};
  final Map<String, AudioSource> _oneShots = {};

  late final Bus _piano;
  final Stopwatch _vibratoClock = Stopwatch();
  Timer? _vibratoTimer;
  double _bendSemitones = 0;
  double _vibratoSemitones = 0;

  /// How long a struck key takes to swell to its full volume.
  Duration attackTime = Duration.zero;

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

    // The bus must be playing before its filter parameters can be set.
    _piano = _soloud.createMixingBus(name: 'piano')..playOnEngine();
    final filters = _piano.filters;
    filters.biquadFilter.activate();
    filters.flangerFilter.activate();
    filters.echoFilter.activate();
    filters.freeverbFilter.activate();
    // A slow, longer sweep than the flanger's default sounds like a chorus.
    filters.flangerFilter.delay().value = 0.012;
    filters.flangerFilter.freq().value = 0.6;
    filters.echoFilter.decay().value = 0.45;
    filters.freeverbFilter.roomSize().value = 0.75;
    setChorusMix(0);
    setEchoMix(0);
    setReverbMix(0);
  }

  Future<void> loadSample(int key, Uint8List wav) async {
    _sources[key] = await _soloud.loadMem('piano_$key.wav', wav);
  }

  void play(int key, double volume) {
    final source = _sources[key];
    if (source == null) return;
    _fadeOut(key, _retriggerTime);
    final SoundHandle handle;
    if (attackTime == Duration.zero) {
      handle = _piano.play(source, volume: volume);
    } else {
      handle = _piano.play(source, volume: 0);
      _soloud.fadeVolume(handle, volume, attackTime);
    }
    final speed = _playSpeed;
    if (speed != 1) _soloud.setRelativePlaySpeed(handle, speed);
    _voices[key] = handle;
  }

  void release(int key) => _fadeOut(key, _releaseTime);

  List<PlaybackDevice> listDevices() => _soloud.listPlaybackDevices();

  /// Switches to [device], or to the system default when null. Sounds that
  /// are playing carry over.
  Future<void> changeDevice(PlaybackDevice? device) =>
      _soloud.changeDevice(newDevice: device);

  void setPianoVolume(double volume) =>
      _soloud.setVolume(_piano.soundHandle!, volume);

  /// Low-pass corner frequency in Hz.
  void setCutoff(double frequency) =>
      _piano.filters.biquadFilter.frequency().value = frequency;

  void setResonance(double resonance) =>
      _piano.filters.biquadFilter.resonance().value = resonance;

  void setChorusMix(double wet) =>
      _piano.filters.flangerFilter.wet().value = wet;

  void setEchoMix(double wet) => _piano.filters.echoFilter.wet().value = wet;

  void setReverbMix(double wet) =>
      _piano.filters.freeverbFilter.wet().value = wet;

  void setPitchBend(double semitones) {
    _bendSemitones = semitones;
    _applyPitch();
  }

  /// Wobbles the pitch by up to [semitones] either way; 0 turns it off.
  void setVibrato(double semitones) {
    _vibratoSemitones = semitones;
    if (semitones == 0) {
      _vibratoTimer?.cancel();
      _vibratoTimer = null;
      _vibratoClock.stop();
      _applyPitch();
    } else {
      _vibratoClock.start();
      _vibratoTimer ??= Timer.periodic(_vibratoTick, (_) => _applyPitch());
    }
  }

  Future<void> loadOneShot(String name, Uint8List wav) async {
    _oneShots[name] = await _soloud.loadMem('$name.wav', wav);
  }

  void playOneShot(String name, double volume) {
    final source = _oneShots[name];
    if (source == null) return;
    _soloud.play(source, volume: volume);
  }

  Future<void> dispose() async {
    _vibratoTimer?.cancel();
    _voices.clear();
    _sources.clear();
    _oneShots.clear();
    if (_soloud.isInitialized) _soloud.deinit();
  }

  /// Playback rate that gives the current pitch bend plus vibrato.
  double get _playSpeed {
    final seconds =
        _vibratoClock.elapsedMicroseconds / Duration.microsecondsPerSecond;
    final wobble =
        _vibratoSemitones * math.sin(2 * math.pi * _vibratoRate * seconds);
    return math.pow(2, (_bendSemitones + wobble) / 12).toDouble();
  }

  void _applyPitch() {
    final speed = _playSpeed;
    // Notes that rang out on their own are still listed until now.
    _voices.removeWhere((_, handle) => !_soloud.getIsValidVoiceHandle(handle));
    for (final handle in _voices.values) {
      _soloud.setRelativePlaySpeed(handle, speed);
    }
  }

  void _fadeOut(int key, Duration time) {
    final handle = _voices.remove(key);
    if (handle == null || !_soloud.getIsValidVoiceHandle(handle)) return;
    _soloud.fadeVolume(handle, 0, time);
    _soloud.scheduleStop(handle, time);
  }
}
