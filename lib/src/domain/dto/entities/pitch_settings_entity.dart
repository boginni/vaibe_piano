import 'pitch_detection_method_enum.dart';

// How the microphone's pitch is found and cleaned. A rule at 0 (1 for the
// median) is off.
class PitchSettingsEntity {
  const PitchSettingsEntity({
    this.method = PitchDetectionMethodEnum.mcleod,
    this.minClarity = 0.8,
    this.gateDecibels = 20,
    this.gateSeconds = 1,
    this.maxJumpCents = 150,
    this.jumpWindows = 2,
    this.median = 3,
  });

  final PitchDetectionMethodEnum method;

  // 0 to 1: how clearly a sound must be a tone to have a pitch.
  final double minClarity;

  // A sound this many dB quieter than the loudest of the last `gateSeconds`
  // has no pitch.
  final double gateDecibels;
  final double gateSeconds;

  // A pitch this far from the last one counts once `jumpWindows` agree.
  final double maxJumpCents;
  final int jumpWindows;

  // The pitch is the median of this many readings.
  final int median;

  PitchSettingsEntity copyWith({
    PitchDetectionMethodEnum? method,
    double? minClarity,
    double? gateDecibels,
    double? gateSeconds,
    double? maxJumpCents,
    int? jumpWindows,
    int? median,
  }) => PitchSettingsEntity(
    method: method ?? this.method,
    minClarity: minClarity ?? this.minClarity,
    gateDecibels: gateDecibels ?? this.gateDecibels,
    gateSeconds: gateSeconds ?? this.gateSeconds,
    maxJumpCents: maxJumpCents ?? this.maxJumpCents,
    jumpWindows: jumpWindows ?? this.jumpWindows,
    median: median ?? this.median,
  );

  @override
  bool operator ==(Object other) =>
      other is PitchSettingsEntity &&
      other.method == method &&
      other.minClarity == minClarity &&
      other.gateDecibels == gateDecibels &&
      other.gateSeconds == gateSeconds &&
      other.maxJumpCents == maxJumpCents &&
      other.jumpWindows == jumpWindows &&
      other.median == median;

  @override
  int get hashCode => Object.hash(
    method,
    minClarity,
    gateDecibels,
    gateSeconds,
    maxJumpCents,
    jumpWindows,
    median,
  );
}
