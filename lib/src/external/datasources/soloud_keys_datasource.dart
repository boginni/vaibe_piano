import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_soloud/flutter_soloud.dart';

class KeySample {
  const KeySample(this.wav, {this.loopStart});

  final Uint8List wav;

  final int? loopStart;
}

class LoadedSound {
  LoadedSound._(this._sources, this._loops, {required this.letRing});

  final Map<int, AudioSource> _sources;
  final Map<int, int> _loops;

  final bool letRing;
}

class SoloudKeysChannel {
  SoloudKeysChannel._(this._soloud, this.name);

  static const _releaseTime = Duration(milliseconds: 220);
  static const _retriggerTime = Duration(milliseconds: 40);
  static const _vibratoTick = Duration(milliseconds: 10);
  static const double _vibratoRate = 5.5;

  static const fadeTime = _releaseTime;

  final SoLoud _soloud;
  final String name;

  LoadedSound? _sound;
  final Map<int, SoundHandle> _voices = {};

  Bus? _bus;
  final Stopwatch _vibratoClock = Stopwatch();
  Timer? _vibratoTimer;
  double _bendSemitones = 0;
  double _vibratoSemitones = 0;

  Duration attackTime = Duration.zero;

  void _open() {
    final bus = _bus = _soloud.createMixingBus(name: 'keys_$name')
      ..playOnEngine();
    final filters = bus.filters;
    filters.biquadFilter.activate();
    filters.flangerFilter.activate();
    filters.echoFilter.activate();
    filters.freeverbFilter.activate();
    filters.flangerFilter.delay().value = 0.012;
    filters.flangerFilter.freq().value = 0.6;
    filters.echoFilter.decay().value = 0.45;
    filters.freeverbFilter.roomSize().value = 0.75;
    setChorusMix(0);
    setEchoMix(0);
    setReverbMix(0);
  }

  void clearSound() {
    releaseAll();
    _sound = null;
  }

  void useSound(LoadedSound sound) {
    final previous = _sound;
    _sound = sound;
    if (previous != null) {
      releaseAll();
    }
  }

  void play(int key, double volume) {
    final sound = _sound;
    final bus = _bus;
    final source = sound?._sources[key];
    if (source == null || bus == null) {
      return;
    }
    _fadeOut(key, _retriggerTime);
    final loopStart = sound!._loops[key];
    final handle = bus.play(
      source,
      volume: attackTime == Duration.zero ? volume : 0,
      looping: loopStart != null,
      loopingStartOffsetAt: loopStart,
    );
    if (attackTime != Duration.zero) {
      _soloud.fadeVolume(handle, volume, attackTime);
    }
    final speed = _playSpeed;
    if (speed != 1) {
      _soloud.setRelativePlaySpeed(handle, speed);
    }
    _voices[key] = handle;
  }

  void release(int key) {
    final sound = _sound;
    if (sound != null && sound.letRing && !sound._loops.containsKey(key)) {
      return;
    }
    _fadeOut(key, _releaseTime);
  }

  void releaseAll() {
    for (final key in _voices.keys.toList()) {
      _fadeOut(key, _releaseTime);
    }
  }

  void setVolume(double volume) {
    final handle = _bus?.soundHandle;
    if (handle != null) {
      _soloud.setVolume(handle, volume);
    }
  }

  void setCutoff(double frequency) =>
      _bus?.filters.biquadFilter.frequency().value = frequency;

  void setResonance(double resonance) =>
      _bus?.filters.biquadFilter.resonance().value = resonance;

  void setChorusMix(double wet) =>
      _bus?.filters.flangerFilter.wet().value = wet;

  void setEchoMix(double wet) => _bus?.filters.echoFilter.wet().value = wet;

  void setReverbMix(double wet) =>
      _bus?.filters.freeverbFilter.wet().value = wet;

  void setReverbRoom({required double size, required double damp}) {
    final reverb = _bus?.filters.freeverbFilter;
    if (reverb == null) {
      return;
    }
    reverb.roomSize().value = size;
    reverb.damp().value = damp;
  }

  void setPitchBend(double semitones) {
    _bendSemitones = semitones;
    _applyPitch();
  }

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

  void _close() {
    _vibratoTimer?.cancel();
    _vibratoTimer = null;
    _voices.clear();
    _sound = null;
    _bus = null;
  }

  double get _playSpeed {
    final seconds =
        _vibratoClock.elapsedMicroseconds / Duration.microsecondsPerSecond;
    final wobble =
        _vibratoSemitones * math.sin(2 * math.pi * _vibratoRate * seconds);
    return math.pow(2, (_bendSemitones + wobble) / 12).toDouble();
  }

  void _applyPitch() {
    final speed = _playSpeed;
    _voices.removeWhere((_, handle) => !_soloud.getIsValidVoiceHandle(handle));
    for (final handle in _voices.values) {
      _soloud.setRelativePlaySpeed(handle, speed);
    }
  }

  void _fadeOut(int key, Duration time) {
    final handle = _voices.remove(key);
    if (handle == null || !_soloud.getIsValidVoiceHandle(handle)) {
      return;
    }
    _soloud.fadeVolume(handle, 0, time);
    _soloud.scheduleStop(handle, time);
  }
}

class SoloudKeysDatasource {
  SoloudKeysDatasource(this._soloud);

  final SoLoud _soloud;

  final Map<String, SoloudKeysChannel> _channels = {};
  bool _open = false;
  int _loadCount = 0;

  void open() {
    _open = true;
    for (final channel in _channels.values) {
      channel._open();
    }
  }

  SoloudKeysChannel channel(String name) => _channels[name] ??= _make(name);

  SoloudKeysChannel _make(String name) {
    final channel = SoloudKeysChannel._(_soloud, name);
    if (_open) {
      channel._open();
    }
    return channel;
  }

  Future<LoadedSound> loadSound(
    Map<int, KeySample> samples, {
    bool letRing = false,
  }) async {
    final load = _loadCount++;
    final sources = <int, AudioSource>{};
    final loops = <int, int>{};
    try {
      for (final MapEntry(:key, :value) in samples.entries) {
        sources[key] = await _soloud.loadMem('key_${load}_$key.wav', value.wav);
        if (value.loopStart case final loopStart?) {
          loops[key] = loopStart;
        }
      }
    } catch (_) {
      for (final source in sources.values) {
        await _soloud.disposeSource(source);
      }
      rethrow;
    }
    return LoadedSound._(sources, loops, letRing: letRing);
  }

  Future<void> disposeSound(LoadedSound sound) async {
    for (final source in sound._sources.values) {
      await _soloud.disposeSource(source);
    }
  }

  void close() {
    for (final channel in _channels.values) {
      channel._close();
    }
    _channels.clear();
    _open = false;
  }
}
