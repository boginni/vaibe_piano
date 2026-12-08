import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/audio_output_entity.dart';

abstract interface class AudioOutputRepository {
  Future<Result<List<AudioOutputEntity>>> listOutputs();

  // Null is the system default. Fails with an AudioOutputFailure. The one
  // chosen is kept as the default for the next runs.
  Future<Result<void>> selectOutput(AudioOutputEntity? output);

  // The name of the output kept as the default; null for the system's.
  Future<Result<String?>> savedOutput();
}
