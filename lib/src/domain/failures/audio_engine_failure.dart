import 'package:error_handler_with_result/error_handler_with_result.dart';

class AudioEngineFailure extends Failure {
  const AudioEngineFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => true;

  @override
  String toString() => 'AudioEngineFailure: $error';
}
