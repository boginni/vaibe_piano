import 'package:error_handler_with_result/error_handler_with_result.dart';

class MicrophoneFailure extends Failure {
  const MicrophoneFailure(this.error, super.stackTrace, {this.denied = false});

  final Object error;
  final bool denied;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'MicrophoneFailure: $error';
}
