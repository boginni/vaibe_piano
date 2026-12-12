import 'package:error_handler_with_result/error_handler_with_result.dart';

class WrittenSongFailure extends Failure {
  const WrittenSongFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'WrittenSongFailure: $error';
}
