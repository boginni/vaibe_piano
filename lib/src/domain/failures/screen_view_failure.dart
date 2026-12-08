import 'package:error_handler_with_result/error_handler_with_result.dart';

class ScreenViewFailure extends Failure {
  const ScreenViewFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ScreenViewFailure: $error';
}
