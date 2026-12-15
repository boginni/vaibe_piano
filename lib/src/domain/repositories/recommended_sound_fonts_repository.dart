import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/recommended_sound_fonts/recommended_sound_fonts_entity.dart';

/// The SoundFonts the app recommends: from its repository, where the list can
/// change without a release, else from the copy the app keeps.
abstract interface class RecommendedSoundFontsRepository {
  Future<Result<RecommendedSoundFontsEntity>> list();
}
