import '../../../domain/dto/entities/devices/pitch_detection_method_enum.dart';
import '../../../domain/dto/entities/devices/pitch_settings_entity.dart';

class PitchSettingsModel extends PitchSettingsEntity {
  const PitchSettingsModel({
    super.method,
    super.minClarity,
    super.gateDecibels,
    super.gateSeconds,
    super.maxJumpCents,
    super.jumpWindows,
    super.median,
    super.maxNotes,
    super.minStrength,
  });

  factory PitchSettingsModel.fromJson(Map<String, dynamic> json) {
    const defaults = PitchSettingsEntity();

    return PitchSettingsModel(
      method:
          PitchDetectionMethodEnum.values.asNameMap()[json['method']] ??
          defaults.method,
      minClarity:
          (json['minClarity'] as num?)?.toDouble() ?? defaults.minClarity,
      gateDecibels:
          (json['gateDecibels'] as num?)?.toDouble() ?? defaults.gateDecibels,
      gateSeconds:
          (json['gateSeconds'] as num?)?.toDouble() ?? defaults.gateSeconds,
      maxJumpCents:
          (json['maxJumpCents'] as num?)?.toDouble() ?? defaults.maxJumpCents,
      jumpWindows:
          (json['jumpWindows'] as num?)?.toInt() ?? defaults.jumpWindows,
      median: (json['median'] as num?)?.toInt() ?? defaults.median,
      maxNotes: (json['maxNotes'] as num?)?.toInt() ?? defaults.maxNotes,
      minStrength:
          (json['minStrength'] as num?)?.toDouble() ?? defaults.minStrength,
    );
  }

  static Map<String, dynamic> toJson(PitchSettingsEntity settings) => {
    'method': settings.method.name,
    'minClarity': settings.minClarity,
    'gateDecibels': settings.gateDecibels,
    'gateSeconds': settings.gateSeconds,
    'maxJumpCents': settings.maxJumpCents,
    'jumpWindows': settings.jumpWindows,
    'median': settings.median,
    'maxNotes': settings.maxNotes,
    'minStrength': settings.minStrength,
  };
}
