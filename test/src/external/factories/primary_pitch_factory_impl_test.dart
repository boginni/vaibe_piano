import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/external/factories/primary_pitch_factory_impl.dart';

void main() {
  group('given pitches heard together, strongest first', () {
    const factory = PrimaryPitchFactoryImpl();

    test('when a note is expected '
        'then the primary is the one nearest it, even if weaker', () {
      expect(
        factory.primaryPitch(
          [81, 61.2],
          expectedNotes: {60},
          recentPitch: null,
        ),
        1,
      );
    });

    test('when nothing is expected '
        'then the primary is the one nearest what was played lately', () {
      expect(
        factory.primaryPitch(
          [81, 62.1],
          expectedNotes: const {},
          recentPitch: 62,
        ),
        1,
      );
    });

    test('when nothing is expected nor was played '
        'then the primary is the strongest', () {
      expect(
        factory.primaryPitch(
          [81, 62],
          expectedNotes: const {},
          recentPitch: null,
        ),
        0,
      );
    });

    test('when two are as near '
        'then the primary is the stronger', () {
      expect(
        factory.primaryPitch(
          [61, 59],
          expectedNotes: {60},
          recentPitch: null,
        ),
        0,
      );
    });
  });
}
