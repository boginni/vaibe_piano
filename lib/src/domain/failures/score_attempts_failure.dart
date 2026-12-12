import 'package:error_handler_with_result/error_handler_with_result.dart';

class ScoreAttemptsFailure extends Failure {
  const ScoreAttemptsFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'ScoreAttemptsFailure: $error';
}
