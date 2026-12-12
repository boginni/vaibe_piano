import 'package:error_handler_with_result/error_handler_with_result.dart';

class SoundChoiceFailure extends Failure {
  const SoundChoiceFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SoundChoiceFailure: $error';
}
