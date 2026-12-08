import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/sound/sound_control_enum.dart';
import '../dto/entities/sound_presets/sound_preset_entity.dart';

abstract interface class SoundPresetRepository {
  Future<Result<List<SoundPresetEntity>>> list();

  Future<Result<void>> save(
    String name,
    Map<SoundControlEnum, double> controls,
  );

  Future<Result<void>> delete(String name);
}
