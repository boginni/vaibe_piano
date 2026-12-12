import 'dart:ffi';
import 'dart:math' as math;

import 'package:ffi/ffi.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:side_outputs/side_outputs.dart';
import 'package:side_outputs/src/side_outputs_bindings.dart';

void main() {
  const side = SideOutputs();
  const frames = 512;
  late Pointer<Float> buffer;
  late Pointer<Float> out;

  setUp(() async {
    buffer = calloc<Float>(frames * 2);
    out = calloc<Float>(frames * 2);
    side.setGain(0, 1);
    await side.open(0, null, offline: true);
  });

  tearDown(() async {
    side.route(0, null);
    await side.close(0);
    calloc
      ..free(buffer)
      ..free(out);
  });

  var phase = 0;

  // A block of the engine's mix through the tap; whether it was left there.
  bool mixBlock([double level = 0.5]) {
    for (var i = 0; i < frames; i++) {
      final wave = level * math.sin(2 * math.pi * 441 * phase++ / 44100);
      buffer[i] = wave;
      buffer[frames + i] = wave;
    }
    sideTapFilter(
      buffer,
      frames,
      frames,
      2,
      44100,
      0,
      nullptr,
      0,
      0,
      Pointer.fromAddress(side.tapAddress(0)),
    );
    return [for (var i = 0; i < frames * 2; i++) buffer[i]].any((s) => s != 0);
  }

  double pull([int count = frames]) {
    sideOutputPull(0, out, count);
    return [
      for (var i = 0; i < count * 2; i++) out[i].abs(),
    ].reduce(math.max);
  }

  test('given a tap routed nowhere '
      'when the engine mixes '
      'then the sound stays in its mix', () {
    expect(mixBlock(), isTrue);
    expect(pull(), 0);
  });

  test('given a tap routed to an output '
      'when the engine mixes '
      'then the sound leaves its mix and is heard on the output', () {
    side.route(0, 0);
    pull();
    final left = [for (var i = 0; i < 6; i++) mixBlock()];
    expect(left, everyElement(isFalse));

    expect(pull(), closeTo(0.5, 0.01));
  });

  test('given half the gain '
      'when it is heard on the output '
      'then it is half as loud', () {
    side
      ..setGain(0, 0.5)
      ..route(0, 0);
    pull();
    for (var i = 0; i < 6; i++) {
      mixBlock(0.2);
    }
    expect(pull(), closeTo(0.1, 0.003));
  });

  test('given an output whose clock runs 0.2% fast '
      'when it plays for a minute '
      'then it never runs dry', () {
    side.route(0, 0);
    for (var i = 0; i < 4; i++) {
      mixBlock();
    }
    var owed = 0.0;
    var silences = 0;
    for (var i = 0; i < 60 * 44100 ~/ frames; i++) {
      mixBlock();
      owed += frames * 1.002;
      while (owed >= 256) {
        owed -= 256;
        if (pull(256) < 0.3 && i > 10) {
          silences++;
        }
      }
    }
    expect(silences, 0);
  });

  test('given an output closed '
      'when the engine mixes '
      'then the sound is back in its mix', () async {
    side.route(0, 0);
    expect(mixBlock(), isFalse);
    await side.close(0);
    expect(side.alive(0), isFalse);
    expect(mixBlock(), isTrue);
  });

  test('given no device of that name '
      'when it is opened '
      'then it fails', () async {
    await expectLater(
      side.open(1, 'no such device'),
      throwsA(isA<SideOutputException>()),
    );
    expect(side.alive(1), isFalse);
  });
}
