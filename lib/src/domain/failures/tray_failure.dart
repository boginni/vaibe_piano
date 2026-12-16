import 'package:error_handler_with_result/error_handler_with_result.dart';

class TrayFailure extends Failure {
  const TrayFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'TrayFailure: $error';
}
