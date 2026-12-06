import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/midi_input_status_entity.dart';

class MidiInputStore extends ChangeNotifier {
  MidiInputStatusEntity _status = const MidiInputStatusEntity();
  Failure? _failure;

  MidiInputStatusEntity get status => _status;

  set status(MidiInputStatusEntity value) {
    _status = value;
    notifyListeners();
  }

  // The last problem watching the devices; cleared by the next status.
  Failure? get failure => _failure;

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }
}
