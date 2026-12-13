import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:flutter/foundation.dart';
import 'package:sheet_music/sheet_music.dart';

import '../../../domain/dto/entities/blank_sheet/played_note_entity.dart';
import '../../../domain/dto/entities/blank_sheet/records/heard_pitches_record.dart';
import '../../../domain/dto/entities/instrument_view/instrument_view_enum.dart';

class BlankSheetStore extends ChangeNotifier {
  bool _running = false;
  bool _started = false;

  /// Whether the cursor runs: from the first note to a silence.
  bool get running => _running;

  set running(bool value) {
    if (value == _running) {
      return;
    }

    _running = value;
    notifyListeners();
  }

  /// Whether anything was played since the sheet was cleared.
  bool get started => _started;

  set started(bool value) {
    if (value == _started) {
      return;
    }

    _started = value;
    notifyListeners();
  }

  bool _paused = false;

  /// Whether the player has stopped the sheet: it takes nothing played.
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

  /// Where the last export was written.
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

  /// What follows is read on the notes' path and every frame, so it changes
  /// without notifying: the sheet and the cursor repaint from their own.
  ScoreEntity? score;
  InstrumentViewEnum instrument = InstrumentViewEnum.piano;
  int bpm = 120;
  int beatsPerBar = 4;

  /// The length notes are rounded to, in quarters.
  double grid = 0.25;
  bool writeNotes = true;
  bool drawDots = true;

  /// Notes held: when each was struck. Notes let go, not written yet.
  final Map<int, double> struck = {};
  final List<PlayedNoteEntity> ended = [];
  double lastEnd = 0;

  /// Everything played since the sheet was cleared, for the export: the
  /// notes, and each reading of the microphone.
  final List<PlayedNoteEntity> played = [];
  final List<HeardPitchesRecord> heard = [];

  /// The pitches sounding, by the note nearest each: where and how far off.
  final traces = ScoreTraceStore();
  final Map<int, List<ScoreTracePointRecord>> dots = {};
}
