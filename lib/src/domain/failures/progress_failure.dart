import 'package:error_handler_with_result/error_handler_with_result.dart';

class ProgressFailure extends Failure {
  const ProgressFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ProgressFailure: $error';
}
