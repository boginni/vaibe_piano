import 'dart:isolate';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../domain/entities/audio_output.dart';
import '../../domain/entities/instrument.dart';
import '../../domain/entities/percussion.dart';
import '../../domain/entities/piano_control.dart';
import '../../domain/entities/piano_range.dart';
import '../../domain/repositories/audio_output_repository.dart';
import '../../domain/repositories/instrument_repository.dart';
import '../../domain/repositories/percussion_repository.dart';
import '../../domain/repositories/sound_repository.dart';
import '../datasources/soloud_audio_datasource.dart';
import '../datasources/soundfont_datasource.dart';
import '../synth/percussion_synthesizer.dart';
import '../synth/piano_tone_synthesizer.dart';

class SoundRepositoryImpl
    implements
        SoundRepository,
        PercussionRepository,
        AudioOutputRepository,
        InstrumentRepository {
  /// Plays the instruments of [_soundFont], when there is one, as well as
  /// the built-in synthesized piano.
  SoundRepositoryImpl(this._audio, [this._soundFont]);

  static const double _minCutoff = 150;
  static const double _maxCutoff = 16000;
  static const double _minResonance = 0.7;
  static const double _maxResonance = 6;
  static const double _bendRange = 2;

  static const _synthId = 'synth';
  static const _presetIdPrefix = 'sf2:';

  /// The General MIDI instrument families, eight programs each.
  static const _families = [
    'Piano', 'Chromatic percussion', 'Organ', 'Guitar', //
    'Bass', 'Strings', 'Ensemble', 'Brass', //
    'Reed', 'Pipe', 'Synth lead', 'Synth pad', //
    'Synth effects', 'Ethnic', 'Percussive', 'Sound effects', //
  ];

  final SoLoudAudioDataSource _audio;
  final SoundFontDataSource? _soundFont;

  List<Instrument> _instruments = const [];
  final Map<String, SoundFontPreset> _presets = {};

  /// Counts selections, so a slow one can tell it was overtaken.
  int _selection = 0;

  @override
  Future<void> initialize() async {
    await _audio.init();
    // Percussion is short enough to render inline, and loading it first lets
    // the metronome run while the instrument is still being prepared.
    for (final voice in Percussion.values) {
      await _audio.loadOneShot(voice.name, PercussionSynthesizer.render(voice));
    }

    final presets = <SoundFontPreset>[];
    try {
      await _soundFont?.open();
      presets.addAll(_soundFont?.presets ?? const []);
    } catch (e, stack) {
      // The built-in piano still works without the SoundFont.
      FlutterError.reportError(
        FlutterErrorDetails(exception: e, stack: stack, library: 'soundfont'),
      );
    }
    presets.sort(
      (a, b) => a.isDrumKit != b.isDrumKit
          ? (a.isDrumKit ? 1 : -1)
          : a.patch != b.patch
          ? a.patch.compareTo(b.patch)
          : a.bank.compareTo(b.bank),
    );
    _presets
      ..clear()
      ..addEntries(
        presets.map((p) => MapEntry('$_presetIdPrefix${p.index}', p)),
      );
    _instruments = [
      for (final MapEntry(key: id, value: preset) in _presets.entries)
        Instrument(
          id: id,
          name: preset.name,
          family: preset.isDrumKit ? 'Drum kits' : _families[preset.patch ~/ 8],
        ),
      const Instrument(id: _synthId, name: 'Synth piano', family: 'Built-in'),
    ];
  }

  @override
  List<Instrument> listInstruments() => _instruments;

  @override
  Future<void> selectInstrument(Instrument instrument) async {
    final selection = ++_selection;
    final Map<int, KeySample> samples;
    final preset = _presets[instrument.id];
    if (preset != null) {
      final notes = await _soundFont!.render(
        preset,
        PianoRange.lowest,
        PianoRange.highest,
      );
      samples = {
        for (var i = 0; i < notes.length; i++)
          if (notes[i] case final note?)
            PianoRange.lowest + i: KeySample(
              note.wav,
              loopStart: note.loopStart,
            ),
      };
    } else if (instrument.id == _synthId) {
      // Synthesis is a few seconds of number crunching; keep it off the UI.
      final wavs = await Isolate.run(
        () => PianoToneSynthesizer.renderRange(
          PianoRange.lowest,
          PianoRange.highest,
        ),
      );
      samples = {
        for (var i = 0; i < wavs.length; i++)
          PianoRange.lowest + i: KeySample(wavs[i]),
      };
    } else {
      throw ArgumentError.value(instrument.id, 'instrument', 'Unknown');
    }
    if (selection != _selection) return;

    final loaded = await _audio.loadInstrument(
      samples,
      letRing: preset?.isDrumKit ?? false,
    );
    if (selection != _selection) {
      await _audio.disposeInstrument(loaded);
      return;
    }
    _audio.useInstrument(loaded);
  }

  @override
  void noteOn(int note, double velocity) {
    // Loudness is perceived roughly as a power of amplitude, so curve it.
    final volume = 0.08 + 0.92 * math.pow(velocity.clamp(0.0, 1.0), 1.6);
    _audio.play(note, volume);
  }

  @override
  void noteOff(int note) => _audio.release(note);

  @override
  void setControl(PianoControl control, double value) {
    final amount = value.clamp(0.0, 1.0);
    switch (control) {
      case .volume:
        _audio.setPianoVolume(PianoControl.volumeGain(amount));
      case .cutoff:
        // Pitch is heard logarithmically, so sweep the filter that way too.
        _audio.setCutoff(
          _minCutoff * math.pow(_maxCutoff / _minCutoff, amount),
        );
      case .resonance:
        _audio.setResonance(
          _minResonance * math.pow(_maxResonance / _minResonance, amount),
        );
      case .attack:
        _audio.attackTime = Duration(
          milliseconds: (1500 * amount * amount).round(),
        );
      case .chorus:
        _audio.setChorusMix(0.6 * amount);
      case .delay:
        _audio.setEchoMix(0.5 * amount);
      case .reverb:
        _audio.setReverbMix(0.5 * amount);
      case .modulation:
        _audio.setVibrato(0.5 * amount);
    }
  }

  @override
  void setPitchBend(double amount) =>
      _audio.setPitchBend(_bendRange * amount.clamp(-1.0, 1.0));

  @override
  void hit(Percussion voice, double volume) =>
      _audio.playOneShot(voice.name, volume.clamp(0.0, 1.0));

  @override
  List<AudioOutput> listOutputs() => [
    for (final device in _audio.listDevices())
      AudioOutput(id: device.id, name: device.name),
  ];

  @override
  Future<void> selectOutput(AudioOutput? output) async {
    if (output == null) return _audio.changeDevice(null);
    // Match by name: ids shift when devices are plugged in or removed.
    final devices = _audio.listDevices();
    final device = devices.where((d) => d.name == output.name).firstOrNull;
    if (device == null) {
      throw StateError('${output.name} is no longer available');
    }
    await _audio.changeDevice(device);
  }

  @override
  Future<void> dispose() => _audio.dispose();
}
