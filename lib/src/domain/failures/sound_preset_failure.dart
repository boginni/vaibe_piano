import 'package:error_handler_with_result/error_handler_with_result.dart';

class SoundPresetFailure extends Failure {
  const SoundPresetFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SoundPresetFailure: $error';
}
