import 'package:error_handler_with_result/error_handler_with_result.dart';

class PracticeViewFailure extends Failure {
  const PracticeViewFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'PracticeViewFailure: $error';
}
