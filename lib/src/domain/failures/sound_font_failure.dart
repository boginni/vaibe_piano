import 'package:error_handler_with_result/error_handler_with_result.dart';

class SoundFontFailure extends Failure {
  const SoundFontFailure(this.error, super.stackTrace);

  final Object error;

  // The built-in synth piano still plays without it.
  @override
  bool get isFatal => false;

  @override
  String toString() => 'SoundFontFailure: $error';
}
