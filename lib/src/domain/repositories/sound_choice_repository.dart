import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/sound/sound_choice_entity.dart';

abstract interface class SoundChoiceRepository {
  Future<Result<SoundChoiceEntity?>> read();

  // Saved once no other choice follows for a moment: a knob being turned
  // gives many.
  Future<Result<void>> save(SoundChoiceEntity choice);

  // Saves at once what is still waiting.
  Future<Result<void>> flush();
}
