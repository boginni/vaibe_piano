import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../../domain/dto/entities/blank_sheet/records/heard_pitches_record.dart';
import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';

class BlankSheetStore extends ChangeNotifier {
  bool _running = false;
  bool _started = false;

  bool get running => _running;

  set running(bool isRunning) {
    if (isRunning == _running) {
      return;
    }

    _running = isRunning;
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

  bool _paused = false;

  bool get paused => _paused;

  set paused(bool isPaused) {
    if (isPaused == _paused) {
      return;
    }

    _paused = isPaused;
    notifyListeners();
  }

  String? _exported;
  Failure? _failure;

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

  /// The [ScoreEntity] drawn, changed without notifying: it's read every frame.
  ScoreEntity? score;
  InstrumentViewEnum instrument = InstrumentViewEnum.piano;
  int bpm = 120;
  int beatsPerBar = 4;

  double grid = 0.25;
  bool writeNotes = true;
  bool drawDots = true;

  final Map<int, double> struck = {};
  final List<PlayedNoteEntity> ended = [];
  double lastEnd = 0;

  final List<PlayedNoteEntity> played = [];
  final List<HeardPitchesRecord> heard = [];

  final traces = ScoreTraceStore();
  final Map<int, List<ScoreTracePointRecord>> dots = {};
}
