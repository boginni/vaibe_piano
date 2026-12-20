import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../../domain/dto/entities/blank_sheet/records/heard_pitches_record.dart';

class PlayAlongSessionStore extends ChangeNotifier {
  bool _paused = false;
  bool _started = false;
  String? _exported;
  Failure? _failure;

  bool get paused => _paused;

  set paused(bool isPaused) {
    if (isPaused == _paused) {
      return;
    }

    _paused = isPaused;
    notifyListeners();
  }

  bool get started => _started;

  set started(bool hasStarted) {
    if (hasStarted == _started) {
      return;
    }

    _started = hasStarted;
    notifyListeners();
  }

  String? get exported => _exported;

  set exported(String? newExported) {
    _exported = newExported;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? newFailure) {
    _failure = newFailure;
    notifyListeners();
  }

  final Map<int, double> struck = {};
  final List<PlayedNoteEntity> played = [];
  final List<HeardPitchesRecord> heard = [];

  void clear() {
    struck.clear();

    played.clear();

    heard.clear();

    _started = false;
    _exported = null;
    _failure = null;
    notifyListeners();
  }
}
