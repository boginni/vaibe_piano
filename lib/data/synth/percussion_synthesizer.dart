import 'dart:math' as math;
import 'dart:typed_data';

import '../../domain/entities/percussion.dart';
import 'wav_encoder.dart';

/// Renders the metronome's percussion voices as WAV files: decaying tones for
/// the pitched ones, filtered noise for the drum kit.
abstract final class PercussionSynthesizer {
  static const int sampleRate = 44100;

  static Uint8List render(Percussion voice) => switch (voice) {
    .clickAccent => _click(1760),
    .click => _click(1175),
    .woodblockAccent => _woodblock(1150),
    .woodblock => _woodblock(860),
    .cowbellAccent => _cowbell(680),
    .cowbell => _cowbell(540),
    .kick => _kick(),
    .snare => _snare(),
    .hiHat => _hiHat(),
  };

  static Uint8List _click(double frequency) => _render(0.06, (t, _) {
    return math.sin(2 * math.pi * frequency * t) * math.exp(-t / 0.008);
  });

  static Uint8List _woodblock(double frequency) => _render(0.18, (t, _) {
    final body = math.sin(2 * math.pi * frequency * t);
    final knock = 0.35 * math.sin(2 * math.pi * frequency * 2.7 * t);
    return body * math.exp(-t / 0.025) + knock * math.exp(-t / 0.008);
  });

  /// Two detuned square waves, as in classic drum machines.
  static Uint8List _cowbell(double frequency) => _render(0.4, (t, _) {
    final low = (frequency * t) % 1 < 0.5 ? 1.0 : -1.0;
    final high = (frequency * 1.48 * t) % 1 < 0.5 ? 1.0 : -1.0;
    final envelope = 0.7 * math.exp(-t / 0.012) + 0.3 * math.exp(-t / 0.09);
    return (low + high) * envelope;
  });

  static Uint8List _kick() {
    var phase = 0.0;
    return _render(0.45, (t, _) {
      // The pitch drops quickly from a punchy thump to a low boom.
      final frequency = 45 + 120 * math.exp(-t / 0.03);
      phase += 2 * math.pi * frequency / sampleRate;
      return math.sin(phase) * math.exp(-t / 0.11);
    });
  }

  static Uint8List _snare() {
    var previous = 0.0;
    return _render(0.28, (t, noise) {
      final rattle = noise - previous;
      previous = noise;
      final drum = math.sin(2 * math.pi * 185 * t) * math.exp(-t / 0.05);
      return 0.6 * drum + 0.5 * rattle * math.exp(-t / 0.06);
    });
  }

  static Uint8List _hiHat() {
    var previous = 0.0;
    var previousDelta = 0.0;
    return _render(0.12, (t, noise) {
      // Differencing twice strips the lows, leaving only the sizzle.
      final delta = noise - previous;
      previous = noise;
      final sizzle = delta - previousDelta;
      previousDelta = delta;
      return sizzle * math.exp(-t / 0.025);
    });
  }

  /// Samples [wave] over [seconds]; it receives the time in seconds and a
  /// fresh white noise value in -1..1.
  static Uint8List _render(
    double seconds,
    double Function(double t, double noise) wave,
  ) {
    final length = (seconds * sampleRate).round();
    final samples = Float64List(length);
    // Seeded so every launch renders the same drums.
    final random = math.Random(7);

    // Avoid a click at the tail.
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
