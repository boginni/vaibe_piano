import 'package:error_handler_with_result/error_handler_with_result.dart';

class MetronomeFailure extends Failure {
  const MetronomeFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'MetronomeFailure: $error';
}
