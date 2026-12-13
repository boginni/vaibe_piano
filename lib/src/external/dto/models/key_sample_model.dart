import 'package:music_synth/music_synth.dart';

import '../../audio/wav_encoder.dart';
import '../../datasources/soloud_keys_datasource.dart';

abstract final class KeySampleModel {
  static Map<int, KeySample> byKey(
    List<KeySampleEntity?> rendered, {
    required int lowestKey,
  }) => {
    for (final (i, sample) in rendered.indexed)
      if (sample != null)
        lowestKey + i: KeySample(
          encodeWav(sample.samples, 1, PcmFormat.sampleRate),
          loopStart: sample.loopStart,
          release: switch (sample.release) {
            // The SoundFont's release is an exponential fall of 80 dB, a 20 dB
            // fall after a quarter of it; SoLoud's fade is linear, 20 dB down
            // at 90% of it, so the fade lasts 0.28 of the release.
            final seconds? => Duration(
              microseconds: (seconds * 0.28 * 1e6).round(),
            ),
            null => null,
          },
        ),
  };
}
