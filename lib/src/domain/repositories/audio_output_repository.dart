import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/devices/audio_output_entity.dart';
import '../dto/entities/devices/audio_outputs_entity.dart';

abstract interface class AudioOutputRepository {
  Future<Result<List<AudioOutputEntity>>> listOutputs();

  /// On a failure, an AudioOutputFailure says what is in use instead.
  Future<Result<void>> use(AudioOutputsEntity outputs);

  Future<Result<void>> keep(AudioOutputsEntity outputs);

  /// As last kept; its devices may be gone.
  Future<Result<AudioOutputsEntity>> kept();
}
