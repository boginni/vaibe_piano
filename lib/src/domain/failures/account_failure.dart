import 'package:error_handler_with_result/error_handler_with_result.dart';

class AccountUnavailableFailure extends Failure {
  const AccountUnavailableFailure(super.stackTrace);

  @override
  bool get isFatal => true;

  @override
  String toString() =>
      'AccountUnavailableFailure: no way to use the app '
      'without an account';
}
