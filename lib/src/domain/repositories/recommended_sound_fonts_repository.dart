import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/recommended_sound_fonts/recommended_sound_fonts_entity.dart';

abstract interface class RecommendedSoundFontsRepository {
  Future<Result<RecommendedSoundFontsEntity>> list();
}
