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

  set running(bool value) {
    if (value == _running) {
      return;
    }

    _running = value;
    notifyListeners();
  }

  bool get started => _started;

  set started(bool value) {
    if (value == _started) {
      return;
    }

    _started = value;
    notifyListeners();
  }

  bool _paused = false;

  bool get paused => _paused;

  set paused(bool value) {
    if (value == _paused) {
      return;
    }

    _paused = value;
    notifyListeners();
  }

  String? _exported;
  Failure? _failure;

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
