import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/sound/sound_choice_entity.dart';

abstract interface class SoundChoiceRepository {
  Future<Result<SoundChoiceEntity?>> read();

  Future<Result<void>> save(SoundChoiceEntity choice);

  Future<Result<void>> flush();
}
