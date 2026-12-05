import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/piano_control.dart';
import '../dto/entities/sound_preset_entity.dart';

abstract interface class SoundPresetRepository {
  // The built-in presets, then the saved ones by name.
  Future<Result<List<SoundPresetEntity>>> list();

  // Saved under `name`, replacing one saved with it before.
  Future<Result<void>> save(String name, Map<PianoControl, double> controls);

  Future<Result<void>> delete(String name);
}
