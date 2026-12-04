import 'package:error_handler_with_result/error_handler_with_result.dart';

import '../dto/entities/audio_output_entity.dart';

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

  // Null is the system default.
  final AudioOutputEntity? output;

  // What plays the sound after falling back.
  final AudioOutputEntity? inUse;

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() =>
      'AudioOutputFailure: ${output?.name ?? 'system default'}: $error';
}
