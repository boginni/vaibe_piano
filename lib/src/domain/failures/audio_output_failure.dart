import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/devices/audio_output_entity.dart';
import '../dto/entities/devices/audio_outputs_entity.dart';

class AudioOutputsUnavailableFailure extends Failure {
  const AudioOutputsUnavailableFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'AudioOutputsUnavailableFailure: $error';
}

class AudioOutputFailure extends Failure {
  const AudioOutputFailure({
    required this.output,
    required this.inUse,
    required this.error,
    required StackTrace stackTrace,
  }) : super(stackTrace);

  final AudioOutputEntity? output;

  final AudioOutputsEntity inUse;

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() =>
      'AudioOutputFailure: ${output?.name ?? 'system default'}: $error';
}
