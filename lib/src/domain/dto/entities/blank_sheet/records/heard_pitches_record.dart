import '../../devices/heard_pitch_entity.dart';

final class HeardPitchesRecord {
  const HeardPitchesRecord({
    required this.quarters,
    required this.pitches,
  });

  final double quarters;
  final List<HeardPitchEntity> pitches;
}
