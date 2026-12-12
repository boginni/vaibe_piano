import 'package:error_handler_with_result/error_handler_with_result.dart';

class AppInfoFailure extends Failure {
  const AppInfoFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'AppInfoFailure: $error';
}
