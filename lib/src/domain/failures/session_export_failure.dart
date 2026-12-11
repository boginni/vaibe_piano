import 'package:error_handler_with_result/error_handler_with_result.dart';

class SessionExportFailure extends Failure {
  const SessionExportFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SessionExportFailure: $error';
}
