import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/audio/held_note_recorder.dart';

void main() {
  const rate = 8000;

  void Function(Float32List) source(double Function(double t) wave) {
    var n = 0;
    return (chunk) {
      for (var i = 0; i < chunk.length; i++) {
        chunk[i] = wave(n++ / rate);
      }
    };
  }

  test('given a sound that dies away '
      'when it is recorded '
      'then it is cut once silent', () {
    final note = HeldNoteRecorder.record(
      source((t) => t < 1.2 ? math.sin(2 * math.pi * 220 * t) : 0),
      sampleRate: rate,
      frequency: 220,
      maxSeconds: 8,
    )!;

    expect(note.loopStart, isNull);
    expect(note.samples.length, 2 * rate);
    expect(note.samples.last, 0);
  });

  test('given a sound still decaying when time runs out '
      'when it is recorded '
      'then it fades out', () {
    final note = HeldNoteRecorder.record(
      source((t) => math.exp(-t) * math.sin(2 * math.pi * 110 * t)),
      sampleRate: rate,
      frequency: 110,
      maxSeconds: 6,
    )!;

    expect(note.loopStart, isNull);
    expect(note.samples.length, 6 * rate);
    expect(note.samples.last, 0);
  });

  test('given a steady sound '
      'when it is recorded '
      'then it loops seamlessly', () {
    double wave(double t) => math.sin(2 * math.pi * 261.6 * t);
    final note = HeldNoteRecorder.record(
      source(wave),
      sampleRate: rate,
      frequency: 261.6,
      maxSeconds: 8,
    )!;

    final start = note.loopStart!;
    final samples = note.samples;
    expect(samples.length, 4 * rate);
    expect(samples.length - start, closeTo(rate, rate / 8));
    final jump = (samples[start] - samples.last).abs();
    final step = (samples[start + 1] - samples[start]).abs();
    expect(jump, lessThan(step * 1.5 + 0.05));
    // The crossfade keeps its loudness rather than cancelling out.
    final tail = samples.sublist(samples.length - rate ~/ 4);
    expect(tail.map((s) => s.abs()).reduce(math.max), greaterThan(0.9));
  });

  test('given a key the instrument has no sound for '
      'when it is recorded '
      'then there is no note', () {
    final note = HeldNoteRecorder.record(
      source((_) => 0),
      sampleRate: rate,
      frequency: 440,
      maxSeconds: 8,
    );

    expect(note, isNull);
  });
}
