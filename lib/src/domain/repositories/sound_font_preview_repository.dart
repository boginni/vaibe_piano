import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/sound/sound_entity.dart';
import '../dto/entities/sound/sound_font_entity.dart';
import '../dto/entities/sound/sound_font_preview_entity.dart';

/// A SoundFont heard before it is added: read from where it is, apart from
/// the one in use, its sounds played on `SynthChannelEntity.preview`.
abstract interface class SoundFontPreviewRepository {
  /// Lets go of the one shown before.
  Future<Result<SoundFontPreviewEntity>> open(SoundFontEntity soundFont);

  /// Puts one of its sounds on the preview channel.
  Future<Result<void>> prepare(SoundEntity sound);

  Future<Result<void>> close();
}
