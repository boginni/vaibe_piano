import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_soloud/flutter_soloud.dart';

/// One sample per key, to load into the engine.
class KeySample {
  const KeySample(this.wav, {this.loopStart});

  final Uint8List wav;

  /// Frame to loop back to while the key is held; null plays it once.
  final int? loopStart;
}

/// An instrument's samples, loaded into the engine.
class LoadedInstrument {
  LoadedInstrument._(this._sources, this._loops, {required this.letRing});

  final Map<int, AudioSource> _sources;
  final Map<int, int> _loops;

  /// Whether keys that play once ring out when released, as drums do.
  final bool letRing;
}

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
  LoadedInstrument? _instrument;
  int _loadCount = 0;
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

  /// Loads [samples], keyed by note, without playing them yet. Hand the
  /// result to [useInstrument], or to [disposeInstrument] if it is no longer
  /// wanted.
  Future<LoadedInstrument> loadInstrument(
    Map<int, KeySample> samples, {
    bool letRing = false,
  }) async {
    // Every load gets fresh names: the engine recognizes sources by name.
    final load = _loadCount++;
    final sources = <int, AudioSource>{};
    final loops = <int, int>{};
    try {
      for (final MapEntry(:key, :value) in samples.entries) {
        sources[key] = await _soloud.loadMem('key_${load}_$key.wav', value.wav);
        if (value.loopStart case final loopStart?) loops[key] = loopStart;
      }
    } catch (_) {
      sources.values.forEach(_soloud.disposeSource);
      rethrow;
    }
    return LoadedInstrument._(sources, loops, letRing: letRing);
  }

  /// Makes the keys play [instrument]. Notes still sounding from the
  /// previous one fade out.
  void useInstrument(LoadedInstrument instrument) {
    final previous = _instrument;
    _instrument = instrument;
    if (previous == null) return;
    for (final key in _voices.keys.toList()) {
      _fadeOut(key, _releaseTime);
    }
    // Disposing a source silences it at once, so let the fades finish.
    Timer(_releaseTime * 2, () => disposeInstrument(previous));
  }

  Future<void> disposeInstrument(LoadedInstrument instrument) async {
    for (final source in instrument._sources.values) {
      await _soloud.disposeSource(source);
    }
  }

  void play(int key, double volume) {
    final instrument = _instrument;
    final source = instrument?._sources[key];
    if (source == null) return;
    _fadeOut(key, _retriggerTime);
    final loopStart = instrument!._loops[key];
    final handle = _piano.play(
      source,
      volume: attackTime == Duration.zero ? volume : 0,
      looping: loopStart != null,
      loopingStartOffsetAt: loopStart,
    );
    if (attackTime != Duration.zero) {
      _soloud.fadeVolume(handle, volume, attackTime);
    }
    final speed = _playSpeed;
    if (speed != 1) _soloud.setRelativePlaySpeed(handle, speed);
    _voices[key] = handle;
  }

  void release(int key) {
    final instrument = _instrument;
    // A drum hit rings out however briefly the key was pressed.
    if (instrument != null &&
        instrument.letRing &&
        !instrument._loops.containsKey(key)) {
      return;
    }
    _fadeOut(key, _releaseTime);
  }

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
    _instrument = null;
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
