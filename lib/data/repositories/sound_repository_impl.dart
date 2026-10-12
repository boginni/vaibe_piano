import 'dart:isolate';
import 'dart:math' as math;

import '../../domain/entities/percussion.dart';
import '../../domain/entities/piano_range.dart';
import '../../domain/repositories/percussion_repository.dart';
import '../../domain/repositories/sound_repository.dart';
import '../datasources/soloud_audio_datasource.dart';
import '../synth/percussion_synthesizer.dart';
import '../synth/piano_tone_synthesizer.dart';

class SoundRepositoryImpl implements SoundRepository, PercussionRepository {
  SoundRepositoryImpl(this._audio);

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
  void hit(Percussion voice, double volume) =>
      _audio.playOneShot(voice.name, volume.clamp(0.0, 1.0));

  @override
  Future<void> dispose() => _audio.dispose();
}
