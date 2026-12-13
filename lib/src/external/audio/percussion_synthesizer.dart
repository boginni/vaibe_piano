import 'dart:math' as math;
import 'dart:typed_data';

import '../../domain/dto/entities/metronome/percussion_enum.dart';
import 'wav_encoder.dart';

abstract final class PercussionSynthesizer {
  static const int sampleRate = 44100;

  static Uint8List render(PercussionEnum voice) => switch (voice) {
    .clickAccent => _clickSound(1760),
    .click => _clickSound(1175),
    .woodblockAccent => _woodblockSound(1150),
    .woodblock => _woodblockSound(860),
    .cowbellAccent => _cowbellSound(680),
    .cowbell => _cowbellSound(540),
    .kick => _kickSound(),
    .snare => _snareSound(),
    .hiHat => _hiHat(),
  };

  static Uint8List _clickSound(double frequency) =>
      _renderSound(0.06, (seconds, _) {
        return math.sin(2 * math.pi * frequency * seconds) *
            math.exp(-seconds / 0.008);
      });

  static Uint8List _woodblockSound(double frequency) =>
      _renderSound(0.18, (seconds, _) {
        final body = math.sin(2 * math.pi * frequency * seconds);
        final knock = 0.35 * math.sin(2 * math.pi * frequency * 2.7 * seconds);

        return body * math.exp(-seconds / 0.025) +
            knock * math.exp(-seconds / 0.008);
      });

  static Uint8List _cowbellSound(double frequency) =>
      _renderSound(0.4, (seconds, _) {
        final low = (frequency * seconds) % 1 < 0.5 ? 1.0 : -1.0;
        final high = (frequency * 1.48 * seconds) % 1 < 0.5 ? 1.0 : -1.0;
        final envelope =
            0.7 * math.exp(-seconds / 0.012) + 0.3 * math.exp(-seconds / 0.09);

        return (low + high) * envelope;
      });

  static Uint8List _kickSound() {
    var phase = 0.0;

    return _renderSound(0.45, (seconds, _) {
      final frequency = 45 + 120 * math.exp(-seconds / 0.03);

      phase += 2 * math.pi * frequency / sampleRate;

      return math.sin(phase) * math.exp(-seconds / 0.11);
    });
  }

  static Uint8List _snareSound() {
    var previousNoise = 0.0;

    return _renderSound(0.28, (seconds, noise) {
      final rattle = noise - previousNoise;

      previousNoise = noise;

      final drum =
          math.sin(2 * math.pi * 185 * seconds) * math.exp(-seconds / 0.05);

      return 0.6 * drum + 0.5 * rattle * math.exp(-seconds / 0.06);
    });
  }

  static Uint8List _hiHat() {
    var previousNoise = 0.0;
    var previousDelta = 0.0;

    return _renderSound(0.12, (seconds, noise) {
      final delta = noise - previousNoise;

      previousNoise = noise;

      final sizzle = delta - previousDelta;

      previousDelta = delta;

      return sizzle * math.exp(-seconds / 0.025);
    });
  }

  static Uint8List _renderSound(
    double seconds,
    double Function(double t, double noise) wave,
  ) {
    final length = (seconds * sampleRate).round();
    final samples = Float64List(length);

    final random = math.Random(7);

    final release = (0.005 * sampleRate).round();

    var peak = 0.0;

    for (var i = 0; i < length; i++) {
      samples[i] = wave(i / sampleRate, random.nextDouble() * 2 - 1);
      if (i >= length - release) samples[i] *= (length - i) / release;
      peak = math.max(peak, samples[i].abs());
    }

    return encodeWav(samples, 0.9 / peak, sampleRate);
  }
}
