import 'dart:math' as math;
import 'dart:typed_data';

/// A recorded key: its samples, and where playback jumps back to while the
/// key is held, for sounds that sustain rather than die away.
class RecordedNote {
  const RecordedNote(this.samples, {this.loopStart});

  final Float32List samples;

  /// Sample index the loop restarts from; the loop runs to the end. Null for
  /// sounds that play once and stop.
  final int? loopStart;
}

/// Records a key held down on a sample-based instrument and turns it into a
/// sample the piano engine can play: sounds that die away are cut once
/// silent, and sounds that hold steady (organs, strings, pads) get a
/// seamless loop so they last as long as the key is held.
abstract final class HeldNoteRecorder {
  /// Below this fraction of the loudest moment's energy (-60 dB) a note is
  /// considered finished.
  static const double _silence = 1e-6;

  /// Two seconds that differ by less than this in loudness count as steady.
  static const double _steadyDb = 2.5;

  /// Records [frequency] Hz held for at most [maxSeconds]. [render] fills
  /// its argument with the next stretch of mono audio. Returns null when the
  /// key makes no sound at all.
  static RecordedNote? record(
    void Function(Float32List chunk) render, {
    required int sampleRate,
    required double frequency,
    required double maxSeconds,
  }) {
    final chunk = sampleRate ~/ 2;
    final maxChunks = math.max(1, (maxSeconds * 2).ceil());
    final out = Float32List(maxChunks * chunk);
    // Mean square of each half second.
    final energy = <double>[];
    var peak = 0.0;

    for (var c = 0; c < maxChunks; c++) {
      final end = (c + 1) * chunk;
      final view = Float32List.sublistView(out, c * chunk, end);
      render(view);
      var sum = 0.0;
      for (final s in view) {
        sum += s * s;
      }
      final level = sum / chunk;
      energy.add(level);
      peak = math.max(peak, level);

      // Not a sound after a full second: this key is outside the instrument.
      if (peak == 0 && c >= 1) return null;
      if (peak > 0 && level < peak * _silence) {
        return RecordedNote(_fadeTail(out, end, sampleRate ~/ 50));
      }
      if (energy.length >= 8 && _isSteady(energy)) {
        return _loop(out, end, sampleRate, frequency);
      }
    }
    if (peak == 0) return null;
    // Still dying away when time ran out: let it fade out gently.
    return RecordedNote(_fadeTail(out, out.length, sampleRate));
  }

  /// Whether the last two seconds are about as loud as the two before.
  static bool _isSteady(List<double> energy) {
    final n = energy.length;
    double mean(int from) =>
        energy.sublist(from, from + 4).reduce((a, b) => a + b) / 4;
    final recent = mean(n - 4);
    final before = mean(n - 8);
    if (recent == 0 || before == 0) return false;
    final db = 10 * math.log(recent / before) / math.ln10;
    return db.abs() < _steadyDb;
  }

  /// Loops roughly the last second of [samples] up to [end], crossfading
  /// the loop's tail into the audio just before its start so the jump back
  /// is inaudible.
  static RecordedNote _loop(
    Float32List samples,
    int end,
    int sampleRate,
    double frequency,
  ) {
    final fade = sampleRate ~/ 4;
    final period = sampleRate / frequency;
    // A whole number of cycles keeps the two crossfaded stretches in phase,
    // so they reinforce rather than cancel each other.
    final cycles = math.max(1, (sampleRate / period).round());
    final rough = (cycles * period).round();
    final length = _bestLength(
      samples,
      end - fade,
      fade,
      rough,
      math.min(period ~/ 2, rough ~/ 8),
    );

    final loopStart = end - length;
    final from = end - fade;
    for (var i = 0; i < fade; i++) {
      final mix = (i + 1) / fade;
      samples[from + i] =
          samples[from + i] * (1 - mix) + samples[from + i - length] * mix;
    }
    return RecordedNote(
      Float32List.fromList(samples.sublist(0, end)),
      loopStart: loopStart,
    );
  }

  /// The loop length within [spread] of [rough] whose crossfade region
  /// starting at [from] best matches the audio one loop earlier.
  static int _bestLength(
    Float32List samples,
    int from,
    int fade,
    int rough,
    int spread,
  ) {
    var best = rough;
    var bestScore = double.negativeInfinity;
    for (var length = rough - spread; length <= rough + spread; length++) {
      if (from - length < 0) continue;
      var score = 0.0;
      for (var i = 0; i < fade; i += 4) {
        score += samples[from + i] * samples[from + i - length];
      }
      if (score > bestScore) {
        bestScore = score;
        best = length;
      }
    }
    return best;
  }

  /// The first [end] samples, ramped down to silence over the last [length].
  static Float32List _fadeTail(Float32List samples, int end, int length) {
    final result = Float32List.fromList(samples.sublist(0, end));
    final fade = math.min(length, end);
    for (var i = 0; i < fade; i++) {
      result[end - 1 - i] *= i / fade;
    }
    return result;
  }
}
