import 'dart:math' as math;
import 'dart:typed_data';

import 'wav_encoder.dart';

/// Renders piano-like tones as WAV files using additive synthesis: a stack of
/// slightly inharmonic partials, the higher ones quieter and faster to decay.
abstract final class PianoToneSynthesizer {
  static const int sampleRate = 44100;
  static const int _maxPartials = 12;

  /// One 16-bit mono WAV per note from [lowest] to [highest], in order.
  static List<Uint8List> renderRange(int lowest, int highest) => [
    for (var note = lowest; note <= highest; note++) render(note),
  ];

  static Uint8List render(int note) {
    final frequency = 440 * math.pow(2, (note - 69) / 12).toDouble();
    // 0 at the bottom of the piano, 1 at the top.
    final height = ((note - 21) / 87).clamp(0.0, 1.0);

    final seconds = 5.0 - 3.2 * height;
    final length = (seconds * sampleRate).round();
    final samples = Float64List(length);

    final rollOff = 1.1 + 1.2 * height;
    final inharmonicity = 0.0001 + 0.0006 * height;
    final fundamentalDecay = seconds / 4;

    for (var k = 1; k <= _maxPartials; k++) {
      final partial = frequency * k * math.sqrt(1 + inharmonicity * k * k);
      if (partial > sampleRate * 0.45) break;

      final step = 2 * math.pi * partial / sampleRate;
      final decay = fundamentalDecay / (1 + 0.35 * (k - 1));
      final decayPerSample = math.exp(-1 / (decay * sampleRate));
      var amplitude = 1 / math.pow(k, rollOff);
      for (var i = 0; i < length; i++) {
        samples[i] += amplitude * math.sin(step * i);
        amplitude *= decayPerSample;
      }
    }

    // Soften the hammer strike and avoid a click at the tail.
    final attack = (0.004 * sampleRate).round();
    final release = (0.06 * sampleRate).round();
    var peak = 0.0;
    for (var i = 0; i < length; i++) {
      if (i < attack) samples[i] *= i / attack;
      if (i >= length - release) samples[i] *= (length - i) / release;
      peak = math.max(peak, samples[i].abs());
    }

    return encodeWav(samples, 0.9 / peak, sampleRate);
  }
}
