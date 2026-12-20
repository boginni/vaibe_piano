import 'dart:async';

import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/devices/midi_input_status_entity.dart';
import '../../../domain/dto/entities/midi_event.dart';

class MidiInputStore extends ChangeNotifier {
  MidiInputStatusEntity _status = const MidiInputStatusEntity();
  Failure? _failure;
  StreamSubscription<MidiEvent>? events;
  StreamSubscription<Result<MidiInputStatusEntity>>? statuses;

  MidiInputStatusEntity get status => _status;

  set status(MidiInputStatusEntity newStatus) {
    _status = newStatus;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? newFailure) {
    _failure = newFailure;
    notifyListeners();
  }
}
