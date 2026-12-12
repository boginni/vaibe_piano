import 'package:error_handler_with_result/error_handler_with_result.dart';

import 'online_failure_reason_enum.dart';

class OnlineFailure extends Failure {
  const OnlineFailure(this.reason, this.error, super.stackTrace);

  final OnlineFailureReasonEnum reason;
  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'OnlineFailure: ${reason.name}: $error';
}
