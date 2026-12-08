import 'package:error_handler_with_result/error_handler_with_result.dart';

class SettingsFailure extends Failure {
  const SettingsFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SettingsFailure: $error';
}
