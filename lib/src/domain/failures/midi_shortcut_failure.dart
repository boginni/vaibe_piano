import 'package:error_handler_with_result/error_handler_with_result.dart';

class MidiShortcutFailure extends Failure {
  const MidiShortcutFailure(this.error, super.stackTrace);

  final Object error;

  @override
  bool get isFatal => false;

  @override
  String toString() => 'MidiShortcutFailure: $error';
}
