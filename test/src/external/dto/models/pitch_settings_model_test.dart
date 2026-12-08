import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_detection_method_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_settings_entity.dart';
import 'package:vaibe_piano/src/external/dto/models/pitch_settings_model.dart';

void main() {
  test(
    'given pitch settings when written and read back then they are the same',
    () {
      const settings = PitchSettingsEntity(
        method: PitchDetectionMethodEnum.autocorrelation,
        minClarity: 0.5,
        gateDecibels: 0,
        gateSeconds: 2,
        maxJumpCents: 300,
        jumpWindows: 4,
        median: 7,
      );

      final read = PitchSettingsModel.fromJson(
        PitchSettingsModel.toJson(settings),
      );

      expect(read, settings);
    },
  );

  test('given settings kept with a value missing when read '
      'then that value takes its default', () {
    final read = PitchSettingsModel.fromJson({'median': 5});

    expect(read, const PitchSettingsEntity().copyWith(median: 5));
  });
}
