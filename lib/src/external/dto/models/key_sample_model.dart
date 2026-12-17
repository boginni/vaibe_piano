import 'package:music_synth/music_synth.dart';

import '../../audio/wav_encoder.dart';
import '../../datasources/records/key_sample_record.dart';

class KeySampleModel extends KeySampleRecord {
  const KeySampleModel(super.wav, {super.loopStart, super.release});

  factory KeySampleModel.fromSample(KeySampleEntity sample) => KeySampleModel(
    encodeWav(sample.samples, 1, pcmSampleRate),
    loopStart: sample.loopStart,
    release: _fadeOf(sample.release),
  );

  static Map<int, KeySampleModel> byKey(
    List<KeySampleEntity?> rendered, {
    required int lowestKey,
  }) {
    final samples = <int, KeySampleModel>{};

    for (var i = 0; i < rendered.length; i++) {
      final sample = rendered[i];

      if (sample != null) {
        samples[lowestKey + i] = KeySampleModel.fromSample(sample);
      }
    }

    return samples;
  }

  /// The SoundFont's release is an exponential fall of 80 dB, a 20 dB fall
  /// after a quarter of it; SoLoud's fade is linear, 20 dB down at 90% of it,
  /// so the fade lasts 0.28 of the release.
  static Duration? _fadeOf(double? releaseSeconds) => releaseSeconds == null
      ? null
      : Duration(microseconds: (releaseSeconds * 0.28 * 1e6).round());
}
