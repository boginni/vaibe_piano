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
    const d = PitchSettingsEntity();
    return PitchSettingsModel(
      method:
          PitchDetectionMethodEnum.values.asNameMap()[json['method']] ??
          d.method,
      minClarity: (json['minClarity'] as num?)?.toDouble() ?? d.minClarity,
      gateDecibels:
          (json['gateDecibels'] as num?)?.toDouble() ?? d.gateDecibels,
      gateSeconds: (json['gateSeconds'] as num?)?.toDouble() ?? d.gateSeconds,
      maxJumpCents:
          (json['maxJumpCents'] as num?)?.toDouble() ?? d.maxJumpCents,
      jumpWindows: (json['jumpWindows'] as num?)?.toInt() ?? d.jumpWindows,
      median: (json['median'] as num?)?.toInt() ?? d.median,
      maxNotes: (json['maxNotes'] as num?)?.toInt() ?? d.maxNotes,
      minStrength: (json['minStrength'] as num?)?.toDouble() ?? d.minStrength,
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
