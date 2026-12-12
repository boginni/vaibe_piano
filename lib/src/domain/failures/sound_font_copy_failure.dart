import 'package:error_handler_with_result/error_handler_with_result.dart';

class SoundFontCopyFailure extends Failure {
  const SoundFontCopyFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SoundFontCopyFailure: $error';
}
