import 'package:error_handler_with_result/error_handler_with_result.dart';

class FingeringFailure extends Failure {
  const FingeringFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'FingeringFailure: $error';
}
