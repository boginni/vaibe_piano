import 'package:error_handler_with_result/error_handler_with_result.dart';

// The microphone could not be listened to: no permission, no device, or (on
// Linux) no parecord to read it with.
class MicrophoneFailure extends Failure {
  const MicrophoneFailure(this.error, super.stackTrace, {this.denied = false});

  final Object error;
  final bool denied;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'MicrophoneFailure: $error';
}
