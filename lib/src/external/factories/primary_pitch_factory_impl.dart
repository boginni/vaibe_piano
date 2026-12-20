import 'dart:math' as math;

import '../../domain/factories/primary_pitch_factory.dart';

class PrimaryPitchFactoryImpl implements PrimaryPitchFactory {
  const PrimaryPitchFactoryImpl();

  @override
  int primaryPitch(
    List<double> pitches, {
    required Set<int> expectedNotes,
    double? recentPitch,
  }) {
    final targets = [
      for (final note in expectedNotes) note.toDouble(),
      ?recentPitch,
    ];

    if (targets.isEmpty || pitches.length < 2) {
      return 0;
    }

    var bestIndex = 0;

    var nearestDistance = double.infinity;

    for (var i = 0; i < pitches.length; i++) {
      var distance = double.infinity;

      for (final target in targets) {
        distance = math.min(distance, (pitches[i] - target).abs());
      }

      if (distance < nearestDistance) {
        bestIndex = i;
        nearestDistance = distance;
      }
    }

    return bestIndex;
  }
}
