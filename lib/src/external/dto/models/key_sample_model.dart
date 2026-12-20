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

  /// MEASURED: a SoundFont release falls 80 dB, SoLoud's fade linearly.
  ///
  /// MEASURED: so the fade lasts 0.28 of the release.
  static Duration? _fadeOf(double? releaseSeconds) => releaseSeconds == null
      ? null
      : Duration(microseconds: (releaseSeconds * 0.28 * 1e6).round());
}
