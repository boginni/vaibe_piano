import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/datasources/soloud_keys_datasource.dart';

void main() {
  test('given a sound with its own release '
      'when a key is let go at 100% and at 50% '
      'then it fades over its release, then half of it', () {
    const release = Duration(milliseconds: 600);

    expect(SoloudKeysChannel.releaseFade(release, 1), release);
    expect(
      SoloudKeysChannel.releaseFade(release, 0.5),
      const Duration(milliseconds: 300),
    );
  });

  test('given a sound with no release of its own '
      'when a key is let go '
      'then it fades over the usual 220 ms', () {
    expect(
      SoloudKeysChannel.releaseFade(null, 1),
      const Duration(milliseconds: 220),
    );
  });

  test('given the release turned to 0% or a very long release '
      'when a key is let go '
      'then the fade stays between 10 ms, so it never clicks, and 6 s', () {
    expect(
      SoloudKeysChannel.releaseFade(null, 0),
      const Duration(milliseconds: 10),
    );
    expect(
      SoloudKeysChannel.releaseFade(const Duration(seconds: 5), 2),
      const Duration(seconds: 6),
    );
  });

  test('given the reverb taking part of the note place '
      'when it is mixed '
      'then the wet is as asked and the bus is not raised', () {
    final plainMix = SoloudKeysChannel.reverbMix(0.5, isAdded: false);
    expect(plainMix.wet, 0.5);
    expect(plainMix.gain, 1);
  });

  test('given the reverb added under the note '
      'when it is mixed '
      'then the note keeps full strength with the same reverb under it', () {
    for (final wet in [0.0, 0.15, 0.5, 1.0]) {
      final mix = SoloudKeysChannel.reverbMix(wet, isAdded: true);
      expect(mix.gain * (1 - mix.wet), closeTo(1, 1e-9));
      expect(mix.gain * mix.wet, closeTo(wet, 1e-9));
    }
  });
}
