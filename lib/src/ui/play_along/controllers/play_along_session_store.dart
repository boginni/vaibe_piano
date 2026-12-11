import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../../domain/dto/entities/devices/heard_pitch_entity.dart';

// What the player did with the song open, for the export.
class PlayAlongSessionStore extends ChangeNotifier {
  bool _paused = false;
  bool _started = false;
  String? _exported;
  Failure? _failure;

  // Whether the player has paused practice: the song takes nothing played.
  bool get paused => _paused;

  set paused(bool value) {
    if (value == _paused) {
      return;
    }
    _paused = value;
    notifyListeners();
  }

  // Whether anything was played to export or clear.
  bool get started => _started;

  set started(bool value) {
    if (value == _started) {
      return;
    }
    _started = value;
    notifyListeners();
  }

  // Where the last export was written.
  String? get exported => _exported;

  set exported(String? value) {
    _exported = value;
    notifyListeners();
  }

  Failure? get failure => _failure;

  set failure(Failure? value) {
    _failure = value;
    notifyListeners();
  }

  // Written on the notes' path, so they change without notifying: the notes
  // held, when each was struck; the notes let go; each microphone reading.
  final Map<int, double> struck = {};
  final List<PlayedNoteEntity> played = [];
  final List<(double, List<HeardPitchEntity>)> heard = [];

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
