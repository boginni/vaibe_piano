import 'package:error_handler_with_result/error_handler_with_result.dart';

class LevelsFailure extends Failure {
  const LevelsFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'LevelsFailure: $error';
}
