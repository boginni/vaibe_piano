import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/devices/audio_output_entity.dart';
import '../dto/entities/devices/audio_outputs_entity.dart';

abstract interface class AudioOutputRepository {
  Future<Result<List<AudioOutputEntity>>> listOutputs();

  /// Uses [outputs]; a failure says what plays instead.
  Future<Result<void>> use(AudioOutputsEntity outputs);

  Future<Result<void>> keep(AudioOutputsEntity outputs);

  Future<Result<AudioOutputsEntity>> kept();
}
