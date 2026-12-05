import 'package:error_handler_with_result/error_handler_with_result.dart';

class SongPlaceFailure extends Failure {
  const SongPlaceFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'SongPlaceFailure: $error';
}
