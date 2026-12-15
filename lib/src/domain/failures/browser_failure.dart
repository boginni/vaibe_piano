import 'package:error_handler_with_result/error_handler_with_result.dart';

class BrowserFailure extends Failure {
  const BrowserFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'BrowserFailure: $error';
}
