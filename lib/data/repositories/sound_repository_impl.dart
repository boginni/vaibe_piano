import 'dart:isolate';
import 'dart:math' as math;

import '../../domain/entities/audio_output.dart';
import '../../domain/entities/percussion.dart';
import '../../domain/entities/piano_control.dart';
import '../../domain/entities/piano_range.dart';
import '../../domain/repositories/audio_output_repository.dart';
import '../../domain/repositories/percussion_repository.dart';
import '../../domain/repositories/sound_repository.dart';
import '../datasources/soloud_audio_datasource.dart';
import '../synth/percussion_synthesizer.dart';
import '../synth/piano_tone_synthesizer.dart';

class SoundRepositoryImpl
    implements SoundRepository, PercussionRepository, AudioOutputRepository {
  SoundRepositoryImpl(this._audio);

  static const double _minCutoff = 150;
  static const double _maxCutoff = 16000;
  static const double _minResonance = 0.7;
  static const double _maxResonance = 6;
  static const double _bendRange = 2;

  final SoLoudAudioDataSource _audio;

  @override
  Future<void> initialize() async {
    await _audio.init();
    // Percussion is short enough to render inline, and loading it first lets
    // the metronome run while the piano is still being synthesized.
    for (final voice in Percussion.values) {
      await _audio.loadOneShot(voice.name, PercussionSynthesizer.render(voice));
    }
    // Synthesis is a few seconds of number crunching; keep it off the UI.
    final samples = await Isolate.run(
      () => PianoToneSynthesizer.renderRange(
        PianoRange.lowest,
        PianoRange.highest,
      ),
    );
    for (var i = 0; i < samples.length; i++) {
      await _audio.loadSample(PianoRange.lowest + i, samples[i]);
    }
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
