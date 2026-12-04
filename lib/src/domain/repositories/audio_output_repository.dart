import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/audio_output_entity.dart';

abstract interface class AudioOutputRepository {
  Future<Result<List<AudioOutputEntity>>> listOutputs();

  // Null is the system default. Fails with an AudioOutputFailure.
  Future<Result<void>> selectOutput(AudioOutputEntity? output);
}
