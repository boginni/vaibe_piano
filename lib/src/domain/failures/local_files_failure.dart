import 'package:error_handler_with_result/error_handler_with_result.dart';

class LocalFilesFailure extends Failure {
  const LocalFilesFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'LocalFilesFailure: $error';
}
