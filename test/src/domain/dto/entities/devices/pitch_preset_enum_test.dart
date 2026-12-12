import 'package:flutter_test/flutter_test.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_preset_enum.dart';
import 'package:vaibe_piano/src/domain/dto/entities/devices/pitch_settings_entity.dart';

void main() {
  test('given the presets '
      'when their settings are looked up '
      'then each is told from the others, and the defaults are one note', () {
    for (final preset in PitchPresetEnum.values) {
      expect(PitchPresetEnum.of(preset.settings), preset);
    }
    expect(
      PitchPresetEnum.of(const PitchSettingsEntity()),
      PitchPresetEnum.oneNote,
    );
    expect(
      PitchPresetEnum.of(const PitchSettingsEntity(median: 9)),
      isNull,
    );
  });
}
