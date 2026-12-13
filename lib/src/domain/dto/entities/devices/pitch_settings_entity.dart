import 'pitch_detection_method_enum.dart';

class PitchSettingsEntity {
  const PitchSettingsEntity({
    this.method = PitchDetectionMethodEnum.mcleod,
    this.minClarity = 0.8,
    this.gateDecibels = 20,
    this.gateSeconds = 1,
    this.maxJumpCents = 150,
    this.jumpWindows = 2,
    this.median = 3,
    this.maxNotes = 1,
    this.minStrength = 0.45,
  });

  final PitchDetectionMethodEnum method;

  final double minClarity;

  final double gateDecibels;
  final double gateSeconds;

  final double maxJumpCents;
  final int jumpWindows;

  final int median;

  /// Notes heard at once; 1 keeps the single-note detection above.
  final int maxNotes;
  final double minStrength;

  bool get several => maxNotes > 1;

  PitchSettingsEntity copyWith({
    PitchDetectionMethodEnum? method,
    double? minClarity,
    double? gateDecibels,
    double? gateSeconds,
    double? maxJumpCents,
    int? jumpWindows,
    int? median,
    int? maxNotes,
    double? minStrength,
  }) => PitchSettingsEntity(
    method: method ?? this.method,
    minClarity: minClarity ?? this.minClarity,
    gateDecibels: gateDecibels ?? this.gateDecibels,
    gateSeconds: gateSeconds ?? this.gateSeconds,
    maxJumpCents: maxJumpCents ?? this.maxJumpCents,
    jumpWindows: jumpWindows ?? this.jumpWindows,
    median: median ?? this.median,
    maxNotes: maxNotes ?? this.maxNotes,
    minStrength: minStrength ?? this.minStrength,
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
      other.median == median &&
      other.maxNotes == maxNotes &&
      other.minStrength == minStrength;

  @override
  int get hashCode => Object.hash(
    method,
    minClarity,
    gateDecibels,
    gateSeconds,
    maxJumpCents,
    jumpWindows,
    median,
    maxNotes,
    minStrength,
  );
}
