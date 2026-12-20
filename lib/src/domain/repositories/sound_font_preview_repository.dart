import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/sound/sound_entity.dart';
import '../dto/entities/sound/sound_font_entity.dart';
import '../dto/entities/sound/sound_font_preview_entity.dart';

abstract interface class SoundFontPreviewRepository {
  Future<Result<SoundFontPreviewEntity>> open(SoundFontEntity soundFont);

  Future<Result<void>> prepare(SoundEntity sound);

  Future<Result<void>> close();
}
