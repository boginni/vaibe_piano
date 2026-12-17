import 'records/key_sample_record.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_soloud/flutter_soloud.dart';

import '../../domain/dto/entities/devices/audio_output_target_enum.dart';
import '../stores/soloud_keys_store.dart';
import 'soloud_routes_datasource.dart';
import '../dto/models/records/reverb_mix_record.dart';

class LoadedSoundModel {
  LoadedSoundModel._(
    this._sources,
    this._loops,
    this._releases, {
    required this.letRing,
  });

  final Map<int, AudioSource> _sources;
  final Map<int, int> _loops;
  final Map<int, Duration> _releases;

  final bool letRing;
}

class SoloudKeysChannel {
  SoloudKeysChannel._(this._soloud, this._routes, this.name, this.target);

  static const _releaseTime = Duration(milliseconds: 220);
  static const _retriggerTime = Duration(milliseconds: 40);
  static const _shortestRelease = Duration(milliseconds: 10);
  static const _longestRelease = Duration(seconds: 6);
  static const _vibratoTick = Duration(milliseconds: 10);
  static const double _vibratoRate = 5.5;

  static const fadeTime = _releaseTime;

  final SoLoud _soloud;
  final SoloudRoutesDatasource _routes;
  final String name;
  final AudioOutputTargetEnum target;

  LoadedSoundModel? _sound;
  final Map<int, SoundHandle> _voices = {};

  Bus? _bus;
  RoutedBus? _routed;
  final Stopwatch _vibratoClock = Stopwatch();
  Timer? _vibratoTimer;
  double _bendSemitones = 0;
  double _vibratoSemitones = 0;

  Duration attackTime = Duration.zero;

  double releaseScale = 1;

  void _openBus() {
    final bus = _bus = _soloud.createMixingBus(name: 'keys_$name')
      ..playOnEngine();

    final filters = bus.filters;

    filters.biquadResonantFilter.activate();

    filters.flangerFilter.activate();

    filters.echoFilter.activate();

    filters.freeverbFilter.activate();

    filters.flangerFilter.delay().value = 0.012;

    filters.flangerFilter.freq().value = 0.6;
    filters.echoFilter.decay().value = 0.45;
    filters.freeverbFilter.roomSize().value = 0.75;
    setChorusMix(0);
    setEchoMix(0);
    _routed = _routes.add(bus, target);
    setReverbMix(0);
  }

  void clearSound() {
    releaseAll();
    _sound = null;
  }

  void useSound(LoadedSoundModel sound) {
    final previousSound = _sound;

    _sound = sound;

    if (previousSound != null) {
      releaseAll();
    }
  }

  void play(int note, double volume) {
    final sound = _sound;

    final bus = _bus;
    final source = sound?._sources[note];

    if (source == null || bus == null) {
      return;
    }

    _fadeOut(note, _retriggerTime);

    final loopStart = sound!._loops[note];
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

    _voices[note] = handle;
  }

  void release(int note) {
    final sound = _sound;

    final keepsRinging =
        sound != null &&
        sound.letRing &&
        sound._loops.containsKey(note) == false;

    if (keepsRinging) {
      return;
    }

    _fadeOut(note, releaseFade(sound?._releases[note], releaseScale));
  }

  static Duration releaseFade(Duration? release, double scale) => Duration(
    microseconds: ((release ?? _releaseTime).inMicroseconds * scale)
        .round()
        .clamp(_shortestRelease.inMicroseconds, _longestRelease.inMicroseconds),
  );

  void releaseAll() {
    for (final note in _voices.keys.toList()) {
      _fadeOut(note, _releaseTime);
    }
  }

  double _volume = 1;
  double _reverb = 0;
  bool _reverbAdded = false;

  /// SoLoud's freeverb crossfades: its dry is 1 - wet, so a note starts
  /// quieter the more reverb there is and swells as the room fills. Added,
  /// the wet is lowered and the bus raised to match, so the note keeps its
  /// full strength with the same reverb under it.
  static ReverbMixRecord reverbMix(
    double wet, {
    required bool added,
  }) => added
      ? ReverbMixRecord(wet: wet / (1 + wet), gain: 1 + wet)
      : ReverbMixRecord(wet: wet, gain: 1);

  bool get reverbAdded => _reverbAdded;

  set reverbAdded(bool added) {
    _reverbAdded = added;
    _applyMix();
  }

  void setVolume(double volume) {
    _volume = volume;
    _applyMix();
  }

  void _applyMix() {
    final bus = _bus;

    if (bus == null) {
      return;
    }

    final mix = reverbMix(_reverb, added: _reverbAdded);

    bus.filters.freeverbFilter.wet().value = mix.wet;

    final handle = bus.soundHandle;

    if (handle != null) {
      _soloud.setVolume(handle, _volume * mix.gain);
    }

    _routed?.setVolume(_volume * mix.gain);
  }

  void setCutoff(double frequency) =>
      _bus?.filters.biquadResonantFilter.frequency().value = frequency;

  void setResonance(double resonance) =>
      _bus?.filters.biquadResonantFilter.resonance().value = resonance;

  void setChorusMix(double wet) =>
      _bus?.filters.flangerFilter.wet().value = wet;

  void setEchoMix(double wet) => _bus?.filters.echoFilter.wet().value = wet;

  void setReverbMix(double wet) {
    _reverb = wet;
    _applyMix();
  }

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

  void _closeBus() {
    _vibratoTimer?.cancel();

    _vibratoTimer = null;

    _voices.clear();

    _sound = null;
    _bus = null;
    _routed = null;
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

  void _fadeOut(int note, Duration time) {
    final handle = _voices.remove(note);
    final isStillSounding =
        handle != null && _soloud.getIsValidVoiceHandle(handle);

    if (isStillSounding) {
      _soloud.fadeVolume(handle, 0, time);
      _soloud.scheduleStop(handle, time);
    }
  }
}

class SoloudKeysDatasource {
  const SoloudKeysDatasource(
    this._soloud,
    this._routes, {
    required this.store,
  });

  final SoLoud _soloud;
  final SoloudRoutesDatasource _routes;
  final SoloudKeysStore store;

  void open() {
    store.isOpen = true;

    for (final channel in store.channels.values) {
      channel._openBus();
    }
  }

  /// The target is where the channel is heard, set when it is first asked for.
  SoloudKeysChannel channel(
    String name, {
    AudioOutputTargetEnum target = AudioOutputTargetEnum.mySound,
  }) => store.channels[name] ??= _makeChannel(name, target);

  SoloudKeysChannel _makeChannel(String name, AudioOutputTargetEnum target) {
    final channel = SoloudKeysChannel._(_soloud, _routes, name, target);

    if (store.isOpen) {
      channel._openBus();
    }

    return channel;
  }

  Future<LoadedSoundModel> loadSound(
    Map<int, KeySampleRecord> samples, {
    bool letRing = false,
  }) async {
    final load = store.loadCount++;

    final sources = <int, AudioSource>{};

    final loops = <int, int>{};
    final releases = <int, Duration>{};

    try {
      for (final keySample in samples.entries) {
        final note = keySample.key;
        final sample = keySample.value;

        sources[note] = await _soloud.loadMem(
          'key_${load}_$note.wav',
          sample.wav,
        );

        if (sample.loopStart case final loopStart?) {
          loops[note] = loopStart;
        }

        if (sample.release case final release?) {
          releases[note] = release;
        }
      }
    } catch (_) {
      for (final source in sources.values) {
        await _soloud.disposeSource(source);
      }

      rethrow;
    }

    return LoadedSoundModel._(sources, loops, releases, letRing: letRing);
  }

  Future<void> disposeSound(LoadedSoundModel sound) async {
    for (final source in sound._sources.values) {
      await _soloud.disposeSource(source);
    }
  }

  void close() {
    for (final channel in store.channels.values) {
      channel._closeBus();
    }

    store.channels.clear();
    _routes.close();
    store.isOpen = false;
  }
}
